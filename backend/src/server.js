require('dotenv').config();
const app = require('./app');

const port = Number(process.env.PORT) || 3000;
app.listen(port, () => {
  console.log(`Server Lapakita jalan di http://localhost:${port}`);
  console.log(`Coba buka: http://localhost:${port}/api/kesehatan`);
});
