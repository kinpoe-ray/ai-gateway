<script setup lang="ts">
import { ArrowRight, Terminal, Shield, Users, Zap, Code } from 'lucide-vue-next'

const codeSnippets = [
  {
    label: 'Claude Code',
    code: `export ANTHROPIC_BASE_URL="https://api.yourgateway.com"
export ANTHROPIC_AUTH_TOKEN="sk-your-token"
claude`
  },
  {
    label: 'OpenAI Codex',
    code: `export OPENAI_BASE_URL="https://api.yourgateway.com/v1"
export OPENAI_API_KEY="sk-your-token"
codex --model gpt-5`
  },
  {
    label: 'Gemini CLI',
    code: `export GOOGLE_GENAI_USE_GDC="true"
export GOOGLE_API_KEY="sk-your-token"
gemini-cli chat`
  }
]

const activeTab = ref(0)

const features = [
  {
    icon: Terminal,
    title: '40+ 模型支持',
    description: '统一接入 OpenAI、Claude、Gemini、DeepSeek 等主流模型'
  },
  {
    icon: Users,
    title: '订阅分摊',
    description: '多人共享订阅，Token 级别精准计费，降低 80% 成本'
  },
  {
    icon: Shield,
    title: '私有化部署',
    description: 'Docker 一键部署，数据完全可控，支持企业级功能'
  },
  {
    icon: Zap,
    title: '原生工具支持',
    description: '完美支持 Claude Code、Codex CLI、Cursor 等原生工具'
  },
  {
    icon: Code,
    title: '格式转换',
    description: 'OpenAI ⇄ Claude ⇄ Gemini 自动转换，无需修改代码'
  }
]
</script>

<template>
  <div class="min-h-screen">
    <!-- Hero Section -->
    <section class="relative overflow-hidden bg-slate-950">
      <!-- 背景网格 -->
      <div class="absolute inset-0 bg-[linear-gradient(to_right,#80808012_1px,transparent_1px),linear-gradient(to_bottom,#80808012_1px,transparent_1px)] bg-[size:24px_24px]" />

      <div class="relative mx-auto max-w-7xl px-6 py-24 sm:py-32 lg:px-8">
        <div class="mx-auto max-w-3xl text-center">
          <!-- 标签 -->
          <div class="mb-8 inline-flex items-center rounded-full bg-slate-900 px-4 py-1.5 text-sm">
            <span class="mr-2 h-2 w-2 rounded-full bg-green-500 animate-pulse" />
            开源 · 私有化 · 企业级
          </div>

          <!-- 主标题 -->
          <h1 class="text-5xl font-bold tracking-tight text-white sm:text-7xl">
            一个 API Key
            <span class="block mt-2 bg-gradient-to-r from-cyan-400 to-blue-500 bg-clip-text text-transparent">
              管理所有 AI 模型
            </span>
          </h1>

          <!-- 副标题 -->
          <p class="mt-6 text-lg leading-8 text-slate-400">
            统一接入 Claude、GPT、Gemini 等 40+ 模型
            <br />
            支持订阅分摊，降低 80% 成本
          </p>

          <!-- CTA 按钮 -->
          <div class="mt-10 flex items-center justify-center gap-x-6">
            <button class="btn-primary">
              立即开始
              <ArrowRight class="ml-2 h-4 w-4" />
            </button>
            <button class="btn-secondary">
              查看文档
            </button>
          </div>

          <!-- 代码演示 -->
          <div class="mt-16">
            <div class="mx-auto max-w-2xl rounded-xl bg-slate-900/50 p-2 shadow-2xl backdrop-blur-sm">
              <div class="flex items-center gap-2 border-b border-slate-800 px-4 py-3">
                <div class="flex gap-1.5">
                  <div class="h-3 w-3 rounded-full bg-red-500" />
                  <div class="h-3 w-3 rounded-full bg-yellow-500" />
                  <div class="h-3 w-3 rounded-full bg-green-500" />
                </div>
                <div class="ml-4 flex gap-4 text-sm text-slate-400">
                  <button
                    v-for="(snippet, i) in codeSnippets"
                    :key="i"
                    @click="activeTab = i"
                    :class="activeTab === i ? 'text-white' : ''"
                  >
                    {{ snippet.label }}
                  </button>
                </div>
              </div>

              <div class="p-6">
                <pre class="overflow-x-auto text-sm text-slate-300"><code>{{ codeSnippets[activeTab].code }}</code></pre>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Features Section -->
    <section class="py-24 sm:py-32">
      <div class="mx-auto max-w-7xl px-6 lg:px-8">
        <div class="mx-auto max-w-2xl text-center">
          <h2 class="text-3xl font-bold tracking-tight text-white sm:text-4xl">
            为什么选择 AI Gateway？
          </h2>
          <p class="mt-4 text-lg text-slate-400">
            功能强大，易于使用，专为开发者设计
          </p>
        </div>

        <div class="mx-auto mt-16 grid max-w-2xl grid-cols-1 gap-8 lg:max-w-4xl lg:grid-cols-3">
          <div
            v-for="feature in features"
            :key="feature.title"
            class="group relative overflow-hidden rounded-2xl bg-slate-900/50 p-8 transition-all hover:bg-slate-900 hover:shadow-xl hover:shadow-cyan-500/10"
          >
            <div class="absolute inset-0 bg-gradient-to-br from-cyan-500/5 to-blue-500/5 opacity-0 transition-opacity group-hover:opacity-100" />

            <component :is="feature.icon" class="relative h-12 w-12 text-cyan-400" />

            <h3 class="relative mt-4 text-xl font-semibold text-white">
              {{ feature.title }}
            </h3>

            <p class="relative mt-2 text-slate-400">
              {{ feature.description }}
            </p>

            <ArrowRight class="relative mt-4 h-5 w-5 text-slate-500 transition-transform group-hover:translate-x-1 group-hover:text-cyan-400" />
          </div>
        </div>
      </div>
    </section>

    <!-- Footer -->
    <footer class="border-t border-slate-800 py-12">
      <div class="mx-auto max-w-7xl px-6 lg:px-8">
        <div class="flex flex-col items-center justify-between gap-4 sm:flex-row">
          <p class="text-sm text-slate-400">
            © 2025 AI Gateway. All rights reserved.
          </p>
          <div class="flex gap-6 text-sm text-slate-400">
            <a href="#" class="hover:text-white">文档</a>
            <a href="#" class="hover:text-white">GitHub</a>
            <a href="#" class="hover:text-white">隐私政策</a>
          </div>
        </div>
      </div>
    </footer>
  </div>
</template>
