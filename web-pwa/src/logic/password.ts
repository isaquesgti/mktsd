
/**
 * Tradução da lógica Swift para TypeScript
 */
export function gerarSenha(data: Date): string {
  // Configuração do calendário ISO8601 com semana começando na segunda
  // No JS/TS, usaremos uma lógica manual para replicar o comportamento do ISO8601 do Swift
  
  const formatter = new Intl.DateTimeFormat('pt-BR', {
    day: '2-digit',
    month: '2-digit',
    year: '2-digit',
  });
  
  const parts = formatter.formatToParts(data);
  const dd = parts.find(p => p.type === 'day')?.value || '';
  const mm = parts.find(p => p.type === 'month')?.value || '';
  const yy = parts.find(p => p.type === 'year')?.value || '';
  
  const dataFormatada = `${dd}${mm}${yy}`;
  
  let codigo = 0;
  for (let i = 0; i < dataFormatada.length; i++) {
    codigo += dataFormatada.charCodeAt(i);
  }
  
  const dia = data.getDate();
  let diaAjustado = dia - 1;
  if (diaAjustado > 25) {
    diaAjustado -= 25;
  }
  
  // Cálculo da semana do ano (ISO 8601)
  const semana = getISOWeek(data);
  let semanaAjustada = semana;
  if (semanaAjustada > 51) {
    semanaAjustada = 0;
  }
  
  const fatorMulti = (diaAjustado * 100) + semanaAjustada + 369;
  const resultado = codigo * fatorMulti;
  
  return String(resultado);
}

function getISOWeek(date: Date): number {
  const d = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
  const dayNum = d.getUTCDay() || 7;
  d.setUTCDate(d.getUTCDate() + 4 - dayNum);
  const yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
  const weekNo = Math.ceil((((d.getTime() - yearStart.getTime()) / 86400000) + 1) / 7);
  return weekNo;
}
