import { ref } from 'vue'

export type Difficulty = 'Easy' | 'Normal' | 'Hard'

export interface AlbumMeta {
  title?: string
  artist?: string[] | string
  year?: number | string | null
  cover?: string | null
  uri?: string | null
}

export function useGame() {
  // setup
  const rounds = ref<number>(5)
  const difficulty = ref<Difficulty>('Normal')
  const genreId = ref<number | null>(null)
  const genreName = ref<string>('')

  // app state
  const isPlaying = ref<boolean>(false)
  const current = ref<number>(1)
  const score = ref<number>(0)

  // timer (affiché dans Summary, piloté par GameView)
  const remainingSeconds = ref<number>(0)

  function timerFor(diff: Difficulty) {
    return diff === 'Easy' ? 90 : diff === 'Hard' ? 30 : 60
  }

  function startGame() {
    isPlaying.value = true
    current.value = 1
    score.value = 0
    remainingSeconds.value = timerFor(difficulty.value)
  }

  function endGame() {
    isPlaying.value = false
    remainingSeconds.value = 0
  }

  function addScore(points: number) {
    score.value += points
  }

  return {
    // setup
    rounds, difficulty, genreId, genreName,
    // app
    isPlaying, current, score, remainingSeconds,
    // helpers
    timerFor, startGame, endGame, addScore
  }
}
