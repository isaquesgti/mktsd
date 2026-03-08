import SwiftUI
import LocalAuthentication
import ActivityKit

struct ContentView: View {
    
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var autenticado = false
    @State private var autenticando = false
    @State private var dataSelecionada = Date()
    @State private var mostrarDatePicker = false
    @State private var liveActivityAtiva = false
    
    var senha: String {
        gerarSenha(data: dataSelecionada)
    }
    
    var body: some View {
        ZStack {
            
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.black,
                    Color.blue.opacity(0.85)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            if autenticado {
                
                VStack(spacing: 30) {
                    
                    HStack {
                        Spacer()
                        
                        Button {
                            mostrarDatePicker.toggle()
                        } label: {
                            Image(systemName: "calendar")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                    }
                    
                    Spacer()
                    
                    Text("Senha do Dia")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.headline)
                    
                    Text(senha)
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(dataSelecionada.formatted(date: .long, time: .omitted))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Button {
                        
                        if liveActivityAtiva {
                            encerrarLiveActivity()
                        } else {
                            iniciarLiveActivity()
                        }
                        
                    } label: {
                        
                        Label(
                            liveActivityAtiva ? "Desativar Live Activity" : "Ativar Live Activity",
                            systemImage: liveActivityAtiva ? "bolt.slash.fill" : "bolt.fill"
                        )
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.white.opacity(0.2))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    Spacer()
                }
                .padding()
                .sheet(isPresented: $mostrarDatePicker) {
                    
                    VStack {
                        
                        DatePicker(
                            "Selecione a data",
                            selection: $dataSelecionada,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .padding()
                        
                        Button("Fechar") {
                            mostrarDatePicker = false
                        }
                        .padding()
                    }
                    .presentationDetents([.medium])
                }
                
            } else {
                
                VStack(spacing: 20) {
                    
                    Image(systemName: "lock.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.white)
                    
                    Text("Autenticando...")
                        .foregroundColor(.white)
                }
            }
        }
        .onAppear {
            autenticar()
            verificarLiveActivity()
        }
        .onChange(of: scenePhase) { _, newPhase in
            
            if newPhase == .background {
                autenticado = false
            }
            
            if newPhase == .active && !autenticado {
                dataSelecionada = Date()
                autenticar()
                verificarLiveActivity()
            }
        }
    }
    
    // MARK: Face ID
    
    func autenticar() {
        
        if autenticando { return }
        autenticando = true
        
        let context = LAContext()
        context.localizedCancelTitle = "Cancelar"
        
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            
            context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Autentique-se para acessar a senha."
            ) { success, _ in
                
                DispatchQueue.main.async {
                    
                    if success {
                        autenticado = true
                        autenticando = false
                    } else {
                        pedirSenha()
                    }
                    
                }
            }
            
        } else {
            pedirSenha()
        }
    }
    
    func pedirSenha() {
        
        let context = LAContext()
        context.localizedCancelTitle = "Cancelar"
        
        context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: "Digite a senha do iPhone"
        ) { success, _ in
            
            DispatchQueue.main.async {
                autenticando = false
                autenticado = success
            }
        }
    }
    
    // MARK: Live Activity
    
    func iniciarLiveActivity() {
        
        let atributos = SenhaActivityAttributes()
        
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        
        let estado = SenhaActivityAttributes.ContentState(
            senha: senha,
            data: formatter.string(from: dataSelecionada)
        )
        
        do {
            _ = try Activity.request(
                attributes: atributos,
                contentState: estado
            )
            
            liveActivityAtiva = true
            
            agendarEncerramentoMeiaNoite()
            
        } catch {
            print("Erro ao iniciar Live Activity")
        }
    }
    
    func encerrarLiveActivity() {
        
        Task {
            for activity in Activity<SenhaActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            
            liveActivityAtiva = false
        }
    }
    
    func verificarLiveActivity() {
        liveActivityAtiva = !Activity<SenhaActivityAttributes>.activities.isEmpty
    }
    
    // MARK: Encerrar à meia-noite
    
    func segundosAteMeiaNoite() -> TimeInterval {
        
        let calendar = Calendar.current
        let agora = Date()
        
        let meiaNoite = calendar.nextDate(
            after: agora,
            matching: DateComponents(hour: 0, minute: 0, second: 0),
            matchingPolicy: .nextTime
        )!
        
        return meiaNoite.timeIntervalSince(agora)
    }
    
    func agendarEncerramentoMeiaNoite() {
        
        let segundos = segundosAteMeiaNoite()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + segundos) {
            encerrarLiveActivity()
        }
    }
}

//
// MARK: Fórmula da senha
//

func gerarSenha(data: Date) -> String {
    
    var calendar = Calendar(identifier: .iso8601)
    calendar.firstWeekday = 2
    calendar.minimumDaysInFirstWeek = 4
    
    let formatter = DateFormatter()
    formatter.dateFormat = "ddMMyy"
    
    let dataFormatada = formatter.string(from: data)
    
    var codigo = 0
    
    for char in dataFormatada {
        codigo += Int(char.asciiValue ?? 0)
    }
    
    var dia = calendar.component(.day, from: data) - 1
    
    if dia > 25 {
        dia -= 25
    }
    
    var semana = calendar.component(.weekOfYear, from: data)
    
    if semana > 51 {
        semana = 0
    }
    
    let fatorMulti = (dia * 100) + semana + 369
    
    let resultado = codigo * fatorMulti
    
    return String(resultado)
}
