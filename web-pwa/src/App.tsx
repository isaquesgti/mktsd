import { useState, useEffect } from 'react';
import { gerarSenha } from './logic/password';
import './index.css';

function App() {
  const [dataSelecionada, setDataSelecionada] = useState(new Date());
  const [mostrarDatePicker, setMostrarDatePicker] = useState(false);
  const [senha, setSenha] = useState('');
  const [copiado, setCopiado] = useState(false);

  useEffect(() => {
    setSenha(gerarSenha(dataSelecionada));
  }, [dataSelecionada]);

  const copiarSenha = () => {
    navigator.clipboard.writeText(senha);
    setCopiado(true);
    setTimeout(() => setCopiado(false), 2000);
  };

  const formatarData = (date: Date) => {
    return new Intl.DateTimeFormat('pt-BR', {
      day: 'numeric',
      month: 'long',
      year: 'numeric'
    }).format(date);
  };

  const handleDateChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const [year, month, day] = e.target.value.split('-').map(Number);
    // Usar meio-dia para evitar problemas de fuso horário
    setDataSelecionada(new Date(year, month - 1, day, 12, 0, 0));
  };

  // Valor para o input date (YYYY-MM-DD)
  const dateInputValue = dataSelecionada.toISOString().split('T')[0];

  return (
    <>
      <div className="vibrancy"></div>

      <header className="header">
        <button className="calendar-btn" onClick={() => setMostrarDatePicker(true)}>
          📅
        </button>
      </header>

      <main className="main-content">
        <span className="label">Senha do Dia</span>
        <h1 className="password-display">{senha}</h1>
        <p className="date-display">{formatarData(dataSelecionada)}</p>
      </main>

      <footer className="actions">
        <button className="btn-primary" onClick={copiarSenha}>
          <span>{copiado ? '✅ Copiado!' : '📋 Copiar Senha'}</span>
        </button>
      </footer>

      <div className={`datepicker-overlay ${mostrarDatePicker ? 'open' : ''}`} onClick={() => setMostrarDatePicker(false)}></div>
      <div className={`datepicker-container ${mostrarDatePicker ? 'open' : ''}`}>
        <h2 style={{ marginBottom: '1.5rem', textAlign: 'center' }}>Selecionar Data</h2>
        <input
          type="date"
          value={dateInputValue}
          onChange={handleDateChange}
        />
        <button className="close-sheet" onClick={() => setMostrarDatePicker(false)}>
          Fechar
        </button>
      </div>
    </>
  );
}

export default App;
