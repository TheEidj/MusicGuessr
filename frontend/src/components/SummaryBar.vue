<template>
  <div class="fixed left-0 right-0 bottom-0">
    <div class="mx-auto px-6 pb-6">
      <div class="bg-stone-950/80 backdrop-blur rounded-2xl px-5 py-4 flex flex-col sm:flex-row items-center sm:items-stretch justify-between gap-4">
        <div class="flex items-center gap-4">
          <div class="hidden sm:block h-12 w-12 rounded-xl bg-indigo-600 text-white font-bold">
            <img v-if="isPlaying" class="w-full h-full p-2" src="@/assets/note.svg"/>
            <img v-else class="w-full h-full p-2" src="../assets/key.svg"/>
          </div>

          <div v-if="!isPlaying">
            <div class="text-sm text-slate-600">Ready ?</div>
            <div class="text-white text-lg font-semibold">
              {{ rounds }} rounds · {{ difficulty }} <span v-if="genreName">· {{ genreName }}</span>
            </div>
          </div>

          <div v-else>
            <div class="text-sm text-slate-600">Partie en cours</div>
            <div class="text-white text-lg font-semibold">
              Round {{ current }} / {{ rounds }} · Score {{ score }}
            </div>
          </div>
        </div>

        <div class="flex items-center gap-3">
          <div
            v-if="isPlaying"
            class="px-3 py-2 rounded-lg border bg-white text-sm font-mono min-w-20 text-center">
            ⏱ {{ remainingSeconds }}s
          </div>

          <button
            v-else
            class="group relative bg-indigo-600 text-white px-5 py-3 rounded-xl font-semibold
             hover:bg-indigo-700 transition disabled:opacity-50 flex items-center gap-2"
            :disabled="!canStart || seeding"
            @click="onStart">
            <span v-if="!seeding" class="inline-flex items-center gap-2">
              Start
              <svg class="h-5 w-5 group-hover:translate-x-0.5 transition" viewBox="0 0 24 24" fill="currentColor">
                <path d="M5 12h14M13 5l7 7-7 7"/>
              </svg>
            </span>
                  <span v-else class="inline-flex items-center gap-2">
              Préparation…
              <svg class="h-5 w-5 animate-spin" viewBox="0 0 24 24" fill="none">
                <circle cx="12" cy="12" r="9" stroke="currentColor" stroke-width="2" opacity=".2"/>
                <path d="M21 12a9 9 0 0 1-9 9" stroke="currentColor" stroke-width="2"/>
              </svg>
            </span>
            <span class="absolute inset-0 rounded-xl ring-2 ring-indigo-400/0 group-hover:ring-indigo-400/40 transition"></span>
          </button>

          <button
            v-if="isPlaying"
            @click="quit"
            class="px-3 py-2 rounded-lg border bg-white hover:bg-slate-50 hover:border-slate-300 text-sm">
            Quitter
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { storeToRefs } from 'pinia'
import { useRouter } from 'vue-router'
import { useGameStore } from '@/stores/game'

const router = useRouter()
const game = useGameStore()
const { isPlaying, rounds, difficulty, genreName, genreId, current, score, remainingSeconds, canStart, seeding } = storeToRefs(game)

async function onStart() {
  // 1) Seed des titres depuis Chosic
  await game.seedTitles()
  // 2) Lance la partie
  game.startGame()
  await router.push({
    name: 'play',
    query: { rounds: String(rounds.value), difficulty: difficulty.value, genre: genreName.value }
  })
}

async function quit() {
  game.endGame()
  await router.push({ name: 'setup' })
}
</script>
