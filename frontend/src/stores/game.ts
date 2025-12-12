// src/stores/game.ts
import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export type Difficulty = 'Easy' | 'Normal' | 'Hard'
export type PlannedTitle = { title: string; artist?: string | null }

export interface AlbumMeta {
  title?: string
  artist?: string[] | string
  year?: number | string | null
  cover?: string | null
  uri?: string | null
}

export const useGameStore = defineStore('game', () => {
  const rounds = ref<number>(5)
  const difficulty = ref<Difficulty>('Normal')
  const genreId = ref<number | null>(null)
  const genreName = ref<string>('')

  const isPlaying = ref<boolean>(false)
  const current = ref<number>(1)
  const score = ref<number>(0)
  const remainingSeconds = ref<number>(0)

  // NEW: titres seedés pour cette partie (par Chosic)
  const plannedTitles = ref<PlannedTitle[]>([])
  const seeding = ref<boolean>(false)

  const canStart = computed(() => !!genreId.value)

  function timerFor(diff: Difficulty) { return diff === 'Easy' ? 90 : diff === 'Hard' ? 30 : 60 }
  function setRounds(n: number) { rounds.value = n }
  function setDifficulty(d: Difficulty) { difficulty.value = d }
  function setGenre(id: number, name: string) { genreId.value = id; genreName.value = name }
  function addScore(points: number) { score.value += points }
  function setRemainingSeconds(s: number) { remainingSeconds.value = s }

  function startGame() {
    isPlaying.value = true
    current.value = 1
    score.value = 0
    remainingSeconds.value = timerFor(difficulty.value)
  }
  function endGame() {
    isPlaying.value = false
    remainingSeconds.value = 0
    plannedTitles.value = []
    seeding.value = false
  }
  function nextRound() { current.value += 1 }

  async function seedTitles() {
    if (!genreName.value) return
    seeding.value = true
    try {
      const params = new URLSearchParams({ genre: genreName.value, count: String(rounds.value) })
      const res = await fetch(`/api/seed/chosic_titles?${params.toString()}`, { headers: { Accept: 'application/json' } })
      const data = await res.json()

      const list = Array.isArray(data.titles) ? data.titles : []
      plannedTitles.value = list
        .map((t: any) => {
          if (typeof t === 'string') return { title: t }
          return { title: String(t?.title || '').trim(), artist: (t?.artist || '').trim() || null }
        })
        .filter((o: any) => o.title)
    } catch (e) {
      console.error(e)
      plannedTitles.value = []
    } finally {
      seeding.value = false
    }
  }

  return {
    rounds, difficulty, genreId, genreName,
    isPlaying, current, score, remainingSeconds,
    plannedTitles, seeding,
    canStart,
    timerFor, setRounds, setDifficulty, setGenre, addScore, setRemainingSeconds,
    startGame, endGame, nextRound, seedTitles,
  }
})
