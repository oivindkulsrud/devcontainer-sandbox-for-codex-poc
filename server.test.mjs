import request from 'supertest';
import { describe, it, expect } from 'vitest';
import server from './server.js';

const { app } = server;

describe('GET /', () => {
  it('returns hello world', async () => {
    const res = await request(app).get('/');
    expect(res.status).toBe(200);
    expect(res.text).toBe('Hello, World!');
  });
});

describe('GET /hello-whale', () => {
  it('returns the whale ASCII art', async () => {
    const res = await request(app).get('/hello-whale');
    expect(res.status).toBe(200);
    expect(res.type).toMatch(/text/);
    expect(res.text).toContain('Hello, Whale!');
    expect(res.text).toContain('___( o)>');
    expect(res.text).toContain('In honor of Docker.');
  });
});

describe('GET /health', () => {
  it('returns status and timestamp', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.type).toMatch(/json/);
    expect(res.body).toHaveProperty('status', 'ok');
    expect(res.body).toHaveProperty('timestamp');
    expect(Number.isNaN(Date.parse(res.body.timestamp))).toBe(false);
  });
});

describe('GET /hello-codex', () => {
  it('returns hello codex', async () => {
    const res = await request(app).get('/hello-codex');
    expect(res.status).toBe(200);
    expect(res.type).toMatch(/text/);
    expect(res.text).toBe('Hello, Codex!');
  });
});
