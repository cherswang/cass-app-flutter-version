// CORS配置示例（Node.js/Express）
const cors = require('cors');

// 允许所有来源（开发环境）
app.use(cors({
  origin: true,
  credentials: true
}));

// 或者指定允许的来源（生产环境）
app.use(cors({
  origin: ['http://localhost:8080', 'http://127.0.0.1:8080'],
  credentials: true
}));

// 对于预检请求
app.options('*', cors());