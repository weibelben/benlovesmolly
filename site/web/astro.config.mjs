// @ts-check
import { defineConfig } from 'astro/config';

// https://astro.build/config
export default defineConfig({
  // Old links to pages that were replaced or renamed go to the new ones.
  redirects: { '/gallery': '/our-story', '/registry': '/donations' },
  vite: {
    // In production nginx sends /api/ to the API container; in `make dev` it
    // goes to the API from `make dev-api`.
    server: { proxy: { '/api': 'http://localhost:8080' } },
  },
});
