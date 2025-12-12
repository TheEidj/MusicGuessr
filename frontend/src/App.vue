<template>
  <div class="w-screen h-screen bg-gradient-to-r from-indigo-900 via-sky-900 to-emerald-900 text-slate-900">
    <!-- header -->
    <HeaderBar />

    <!-- contenu (vue courante) -->
    <main class="w-full mx-auto px-6 pb-28 pt-4">
      <router-view />
    </main>

    <!-- summary / start -->
    <SummaryBar />

    <!-- splash -->
    <transition name="fade">
      <div v-if="showSplash" class="fixed inset-0 z-50 grid place-items-center bg-indigo-900">
        <div class="text-center">
          <div class="mx-auto mb-6 h-60 w-60 rounded-2xl grid place-items-center">
            <img src="@/assets/logo.png" class="w-full h-full">
          </div>
          <h1 class="text-2xl font-extrabold text-white">GenderGuessr</h1>
          <p class="mt-2 text-slate-300">loading crates…</p>
        </div>
      </div>
    </transition>
  </div>
</template>

<script lang="ts" setup>
import { onMounted, ref } from 'vue'
import HeaderBar from './components/HeaderBar.vue'
import SummaryBar from './components/SummaryBar.vue'

const showSplash = ref(true)
onMounted(async () => {
  await new Promise(r => setTimeout(r, 700))
  showSplash.value = false
})
</script>

<style scoped>
.fade-enter-active, .fade-leave-active { transition: opacity .25s ease; }
.fade-enter-from, .fade-leave-to { opacity: 0; }
</style>
