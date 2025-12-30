import express from 'express';
import dotenv from 'dotenv';
import { config } from './config';
import postsRouter from './routes/posts';

dotenv.config();

const app = express();
const port = process.env.PORT || 3000;

app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'social-poster' });
});

app.use('/posts', postsRouter);

app.listen(port, () => {
  console.log(`Social Poster running at http://localhost:${port}`);
  console.log(`Queue connected to: ${config.redis.host}:${config.redis.port}`);
});
