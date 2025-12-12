import { createRouter, createWebHistory } from 'vue-router'
import SetupView from '@/views/SetupView.vue'
import GameView from '@/views/GameView.vue'
import { useGameStore } from '@/stores/game'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', name: 'setup', component: SetupView },
    { path: '/play', name: 'play', component: GameView },
  ],
})

router.afterEach((to) => {
  if (to.name === 'setup') {
    const game = useGameStore()
    if (game.isPlaying) game.endGame()
  }
})

export default router
