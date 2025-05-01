// Web Worker para operaciones pesadas
let websocket = null;

self.onmessage = function(e) {
  const { type, data } = e.data;
  
  switch (type) {
    case 'INIT_WEBSOCKET':
      initWebSocket(data.url);
      break;
    case 'PROCESS_CRYPTO_DATA':
      processCryptoData(data);
      break;
    case 'CLOSE_WEBSOCKET':
      closeWebSocket();
      break;
  }
};

function initWebSocket(url) {
  if (websocket) {
    websocket.close();
  }

  websocket = new WebSocket(url);
  
  websocket.onmessage = function(event) {
    const data = JSON.parse(event.data);
    processCryptoData(data);
  };

  websocket.onerror = function(error) {
    self.postMessage({ type: 'WS_ERROR', error: error.message });
  };
}

function processCryptoData(data) {
  // Procesar datos de criptomonedas en segundo plano
  try {
    // Realizar cálculos pesados aquí
    const processed = data.map(item => ({
      ...item,
      calculated: calculateMetrics(item)
    }));
    
    self.postMessage({ type: 'PROCESSED_DATA', data: processed });
  } catch (error) {
    self.postMessage({ type: 'PROCESSING_ERROR', error: error.message });
  }
}

function calculateMetrics(crypto) {
  // Cálculos de métricas que pueden ser pesados
  return {
    volatility: calculateVolatility(crypto.prices),
    trend: calculateTrend(crypto.prices),
    movingAverage: calculateMA(crypto.prices)
  };
}

function calculateVolatility(prices) {
  if (!prices || prices.length < 2) return 0;
  const returns = [];
  for (let i = 1; i < prices.length; i++) {
    returns.push((prices[i] - prices[i-1]) / prices[i-1]);
  }
  return standardDeviation(returns);
}

function calculateTrend(prices) {
  if (!prices || prices.length < 2) return 0;
  return (prices[prices.length - 1] - prices[0]) / prices[0];
}

function calculateMA(prices, period = 20) {
  if (!prices || prices.length < period) return 0;
  const sum = prices.slice(-period).reduce((a, b) => a + b, 0);
  return sum / period;
}

function standardDeviation(values) {
  const avg = average(values);
  const squareDiffs = values.map(value => Math.pow(value - avg, 2));
  return Math.sqrt(average(squareDiffs));
}

function average(values) {
  return values.reduce((a, b) => a + b, 0) / values.length;
}

function closeWebSocket() {
  if (websocket) {
    websocket.close();
    websocket = null;
  }
}