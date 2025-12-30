import { Router } from 'express';
import { addToQueue } from '../services/queue';

const router = Router();

router.post('/schedule', async (req, res) => {
  try {
    const job = await addToQueue(req.body);
    res.json({
      job_id: job.id,
      status: 'scheduled',
      scheduled_time: req.body.scheduled_time,
      platform: req.body.platform
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to schedule post' });
  }
});

router.post('/now', async (req, res) => {
  try {
    const job = await addToQueue({ ...req.body, scheduled_time: null });
    res.json({
      job_id: job.id,
      status: 'queued_for_immediate_publish',
      platform: req.body.platform
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to post now' });
  }
});

export default router;
