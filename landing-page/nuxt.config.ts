// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  compatibilityDate: '2024-04-03',
  devtools: { enabled: true },

  modules: ['@nuxtjs/tailwindcss'],

  app: {
    head: {
      title: 'AI Gateway - 一个 API Key 管理所有 AI 模型',
      meta: [
        { charset: 'utf-8' },
        { name: 'viewport', content: 'width=device-width, initial-scale=1' },
        { name: 'description', content: '统一接入 Claude、GPT、Gemini 等 40+ AI 模型，支持订阅分摊，降低 80% 成本' },
        { name: 'keywords', content: 'AI Gateway, Claude API, OpenAI API, Gemini API, 订阅分摊, API 聚合' },
        { property: 'og:title', content: 'AI Gateway - 一个 API Key 管理所有 AI 模型' },
        { property: 'og:description', content: '统一接入 Claude、GPT、Gemini 等 40+ AI 模型，支持订阅分摊' },
        { property: 'og:type', content: 'website' },
        { property: 'og:url', content: 'https://yourgateway.com' },
      ],
      link: [
        { rel: 'icon', type: 'image/x-icon', href: '/favicon.ico' }
      ]
    }
  },

  tailwindcss: {
    cssPath: '~/assets/css/tailwind.css',
    configPath: 'tailwind.config.js'
  }
})
