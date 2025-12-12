<template>
  <div class="grid lg:grid-cols-5 gap-6">
    <!-- Rounds -->
    <section class="lg:col-span-2 space-y-6">
      <div class="bg-stone-950/80 rounded-2xl text-white p-6">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-sm font-semibold uppercase tracking-wide text-white">Rounds</h2>
        </div>
        <div class="flex flex-wrap gap-2" role="radiogroup">
          <label v-for="n in [4,5,7,10,12,15,20]" :key="n" class="relative">
            <input class="sr-only peer" type="radio" name="rounds" :value="n" :checked="rounds===n" @change="game.setRounds(n)" />
            <span class="inline-flex items-center justify-center px-3 py-2 rounded-xl border bg-stone-950/80 text-sm cursor-pointer
                         hover:border-indigo-300 hover:bg-indigo-50/70 transition
                         peer-checked:bg-indigo-600 peer-checked:text-white peer-checked:border-indigo-600">
              {{ n }}
            </span>
          </label>
        </div>
      </div>

      <!-- Difficulty -->
      <div class="bg-stone-950/80 rounded-2xl text-white p-6">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-sm font-semibold uppercase tracking-wide text-white">Mode</h2>
        </div>
        <div class="grid grid-cols-1 sm:grid-cols-3 gap-3" role="radiogroup">
          <label class="relative">
            <input class="sr-only peer" type="radio" name="difficulty" value="Easy" :checked="difficulty==='Easy'" @change="game.setDifficulty('Easy')" />
            <div class="rounded-2xl border p-4 cursor-pointer hover:border-emerald-300 hover:bg-emerald-50/60
                        peer-checked:bg-emerald-600 peer-checked:text-white peer-checked:border-emerald-600">
              <div class="flex items-center justify-between"><div class="font-semibold">Easy</div><span class="text-xs opacity-70">90s</span></div>
            </div>
          </label>
          <label class="relative">
            <input class="sr-only peer" type="radio" name="difficulty" value="Normal" :checked="difficulty==='Normal'" @change="game.setDifficulty('Normal')" />
            <div class="rounded-2xl border p-4 cursor-pointer hover:border-indigo-300 hover:bg-indigo-50/60
                        peer-checked:bg-indigo-600 peer-checked:text-white peer-checked:border-indigo-600">
              <div class="flex items-center justify-between"><div class="font-semibold">Normal</div><span class="text-xs opacity-70">60s</span></div>
            </div>
          </label>
          <label class="relative">
            <input class="sr-only peer" type="radio" name="difficulty" value="Hard" :checked="difficulty==='Hard'" @change="game.setDifficulty('Hard')" />
            <div class="rounded-2xl border p-4 cursor-pointer hover:border-rose-300 hover:bg-rose-50/60
                        peer-checked:bg-rose-600 peer-checked:text-white peer-checked:border-rose-600">
              <div class="flex items-center justify-between"><div class="font-semibold">Hard</div><span class="text-xs opacity-70">30s</span></div>
            </div>
          </label>
        </div>
      </div>
    </section>

    <!-- Genres -->
    <section class="lg:col-span-3 space-y-4">
      <div class="bg-stone-950/80 rounded-2xl text-white p-6">
        <div class="flex items-center justify-between gap-3 mb-4">
          <h2 class="text-sm font-semibold uppercase tracking-wide text-white">Genres (Discogs)</h2>
          <div class="relative w-72 max-w-full">
            <input v-model.trim="query" type="text" placeholder="Rechercher un genre…"
                   class="w-full pl-9 pr-3 py-2 rounded-xl border bg-stone-950/80 focus:outline-none focus:ring-2 focus:ring-indigo-500"/>
            <svg class="absolute left-2.5 top-2.5 h-5 w-5 text-slate-400" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24"><path stroke="currentColor" stroke-linecap="round" stroke-width="2" d="m21 21-5.2-5.2M10.5 18a7.5 7.5 0 1 1 0-15 7.5 7.5 0 0 1 0 15Z"/></svg>
          </div>
        </div>

        <div v-if="loading" class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-2">
          <div v-for="i in 8" :key="i" class="h-10 rounded-xl bg-black animate-pulse"></div>
        </div>

        <div v-else class="flex flex-wrap gap-2 max-h-[300px] overflow-auto pr-2">
          <label v-for="g in filteredGenres" :key="g.id" class="relative">
            <input class="sr-only peer" type="radio" name="genre" :value="g.id" v-model.number="genreProxy" />
            <span class="inline-flex items-center gap-2 px-3 py-2 rounded-2xl border bg-black text-sm cursor-pointer
                         hover:border-indigo-300 hover:bg-indigo-50/60 transition
                         peer-checked:bg-indigo-600 peer-checked:text-white peer-checked:border-indigo-600">
              {{ g.name }}
            </span>
          </label>
        </div>
      </div>
    </section>
  </div>
</template>

<script lang="ts" setup>
import { ref, onMounted, computed } from 'vue'
import { storeToRefs } from 'pinia'
import { useGameStore, type Difficulty } from '@/stores/game'

type Genre = { id: number; name: string; slug: string }

const game = useGameStore()
if (game.isPlaying) game.endGame()
const { rounds, difficulty, genreId, genreName } = storeToRefs(game)

const loading = ref(false)
const genres  = ref<Genre[]>([])
const query = ref('')

async function fetchJSON(url: string) {
  const res = await fetch(url, { headers: { Accept: 'application/json' } })
  if (!res.ok) throw new Error(`HTTP ${res.status}`)
  return res.json()
}

onMounted(async () => {
  loading.value = true
  try {
    genres.value = await fetchJSON('/api/genres')
    // Si aucun genre choisi, on prend le premier (souvent “Blues” si tri alpha côté API)
    if (genres.value.length && !genreId.value) {
      const g = genres.value[0]
      game.setGenre(g.id, g.name)
    }
  } finally {
    loading.value = false
  }
})

const filteredGenres = computed(() => {
  const q = query.value.trim().toLowerCase()
  if (!q) return genres.value
  return genres.value.filter(g => g.name.toLowerCase().includes(q))
})

/* Proxies v-model <-> Store (arrangent la synchro visuelle des radios) */
const roundsProxy = computed<number>({
  get: () => rounds.value,
  set: (n) => game.setRounds(n),
})
const difficultyProxy = computed<Difficulty>({
  get: () => difficulty.value,
  set: (d) => game.setDifficulty(d),
})
const genreProxy = computed<number | null>({
  get: () => genreId.value,
  set: (id) => {
    const g = genres.value.find(x => x.id === id)
    if (g) game.setGenre(g.id, g.name)
  },
})
</script>
