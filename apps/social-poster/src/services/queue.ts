import Queue from 'bull';
import { config } from '../config';

export const postQueue = new Queue('post-queue', {
  redis: config.redis
});

postQueue.process(async (job) => {
  console.log('Processing job:', job.id);
  // Implementation of posting logic would go here
  // For now we just log it
  return { status: 'published', platform: job.data.platform };
});

export const addToQueue = async (data: any) => {
  return await postQueue.add(data, {
    delay: data.scheduled_time ? new Date(data.scheduled_time).getTime() - Date.now() : 0
  });
};
