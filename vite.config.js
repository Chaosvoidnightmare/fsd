import { defineConfig } from 'vite'


// https://vite.dev/config/
export default defineConfig({
  plugins: [],
  server: {
    host: true,
    allowedHosts: ['keiko-pseudoperipteral-moshe.ngrok-free.dev'],
    proxy: {
      '/api': {
        target: 'http://localhost:5000',
        changeOrigin: true,
        secure: false,
      },
    },
  },
  build: {
    rollupOptions: {
      input: {
        main: 'index.html',
        parts: 'parts.html',
        builds: 'builds.html',
        partInfo: 'part-info.html',
        admin: 'admin.html',
      },
    },
  },
})
