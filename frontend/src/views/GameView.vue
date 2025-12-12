<template>
  <div ref="rootEl" class="relative overflow-hidden rounded-3xl p-6 md:p-8 bg-gradient-to-br from-stone-900/90 via-stone-950/90 to-black shadow-2xl ring-1 ring-white/10">
    <!-- FX background -->
    <div class="pointer-events-none absolute -inset-20 -z-10">
      <div class="absolute -top-24 -left-10 h-72 w-72 rounded-full bg-indigo-500/20 blur-3xl"></div>
      <div class="absolute top-10 -right-10 h-72 w-72 rounded-full bg-emerald-500/20 blur-3xl"></div>
      <div class="absolute bottom-0 left-1/3 h-72 w-72 rounded-full bg-fuchsia-500/10 blur-3xl"></div>
    </div>

    <!-- Timer bar -->
    <div class="mb-5 h-2 w-full rounded-full bg-white/10">
      <div
        ref="timerBarEl"
        class="h-2 rounded-full bg-gradient-to-r from-indigo-400 via-fuchsia-400 to-emerald-400 shadow-[0_0_20px_rgba(99,102,241,0.6)]"
        :style="{ width: timerPct + '%' }"
      />
    </div>

    <div v-if="loading" class="grid place-items-center py-16 text-center text-white/80">
      <div class="flex items-center gap-3">
        <div class="h-3 w-3 animate-ping rounded-full bg-white/70"></div>
        Chargement…
      </div>
    </div>

    <div v-else>
      <!-- Album header -->
      <div ref="cardEl" class="flex flex-col items-start gap-6 md:flex-row md:items-center">
        <div class="relative">
          <img
            v-if="album?.cover"
            ref="coverEl"
            :src="album.cover"
            alt="cover"
            class="aspect-square h-56 w-56 rounded-2xl object-cover shadow-2xl ring-1 ring-white/10"
          />
          <div v-else class="grid h-56 w-56 place-items-center rounded-2xl bg-white/5 text-white/60 ring-1 ring-white/10">
            —
          </div>
          <!-- parallax shine -->
          <div class="pointer-events-none absolute inset-0 rounded-2xl bg-gradient-to-tr from-white/0 via-white/0 to-white/20 opacity-0" ref="shineEl"></div>
        </div>

        <div class="flex-1">
          <h2 class="text-balance bg-gradient-to-r from-white via-white to-white/70 bg-clip-text text-3xl font-extrabold leading-tight text-transparent md:text-4xl">
            {{ album?.title || 'Album' }}
          </h2>
          <p class="mt-1 text-white/80">
            {{ Array.isArray(album?.artist) ? album?.artist?.join(', ') : album?.artist }}
            <span v-if="album?.year">— {{ album?.year }}</span>
          </p>
          <p class="mt-2 text-xs text-slate-200/80">
            <a v-if="album?.uri" :href="album?.uri" target="_blank" class="inline-flex items-center gap-1 underline underline-offset-4 hover:text-white">
              Voir sur Discogs
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" class="h-3 w-3"><path fill="currentColor" d="M14 3h7v7h-2V6.41l-9.29 9.3-1.42-1.42l9.3-9.29H14zM5 5h5v2H7v10h10v-3h2v5H5z"/></svg>
            </a>
          </p>
        </div>
      </div>

      <!-- Slots -->
      <div class="mt-8">
        <div class="mb-3 text-sm font-medium tracking-wide text-white/80">Trouve les styles (dans l’ordre si possible)</div>
        <div class="flex flex-wrap gap-3">
          <button
            v-for="(slot, idx) in slots"
            :key="idx"
            ref="setSlotBtn"
            @click="clearSlot(idx); ripple($event)"
            class="group relative min-w-36 overflow-hidden rounded-2xl border border-white/15 bg-white/[0.03] px-4 py-3 text-left text-sm text-white/90 backdrop-blur transition hover:border-white/30 focus:outline-none focus:ring-2 focus:ring-indigo-400/50"
            :class="selected[idx] ? 'shadow-[inset_0_0_0_1px_rgba(99,102,241,.4)] bg-indigo-600/10' : ''">
            <span class="truncate">{{ selected[idx] || '—' }}</span>
            <span v-if="selected[idx]" class="ml-2 text-xs text-slate-300">✕</span>
          </button>
        </div>
      </div>

      <!-- Candidats -->
      <div class="mt-8">
        <div class="mb-3 text-sm font-medium tracking-wide text-white/80">Candidats</div>
        <div class="flex flex-wrap gap-2">
          <button
            v-for="c in candidates"
            :key="c"
            ref="setCandidateBtn"
            @click="pickCandidateFX(c, $event)"
            class="candidate-btn relative overflow-hidden rounded-2xl border border-white/15 bg-white/[0.03] px-3 py-2 text-sm text-white/90 backdrop-blur transition hover:border-indigo-300/60 hover:bg-indigo-400/10 disabled:cursor-not-allowed disabled:opacity-40"
            :disabled="isPicked(c) || revealed"
          >
            {{ c }}
          </button>
        </div>
      </div>

      <!-- Résultat -->
      <div v-if="revealed" class="mt-8 border-t border-white/10 pt-5">
        <div class="text-sm text-slate-200/90">
          <div class="mb-2"><span class="font-semibold">Styles corrects :</span> <span class="ml-2">{{ correct.join(' → ') }}</span></div>
          <div class="mb-2"><span class="font-semibold">Ta proposition :</span> <span class="ml-2">{{ selected.filter(Boolean).join(' → ') || '—' }}</span></div>
          <div class="font-semibold"><span>+<span ref="pointsEl">{{ lastPoints }}</span> points</span></div>
        </div>
        <button @click="next" class="mt-4 inline-flex items-center gap-2 rounded-xl bg-emerald-500 px-4 py-2 font-medium text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-600">
          Manche suivante
          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="currentColor"><path d="M5 12h12l-4-4l1.41-1.41L21.83 12l-7.42 7.41L13 18l4-4H5z"/></svg>
        </button>
      </div>

      <!-- Actions -->
      <div class="mt-6 flex items-center justify-end gap-3" v-else>
        <button
          @click="submitFX"
          class="relative inline-flex items-center gap-2 rounded-xl bg-indigo-600 px-4 py-2 font-medium text-white shadow-lg shadow-indigo-600/30 transition hover:bg-indigo-700 disabled:opacity-50"
          :disabled="selected.filter(Boolean).length===0"
        >
          <span>Valider</span>
          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="currentColor"><path d="M9 16.2 4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4z"/></svg>
        </button>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { onMounted, onBeforeUnmount, ref, computed, watch, useTemplateRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { storeToRefs } from 'pinia'
import { useGameStore, type Difficulty, type AlbumMeta } from '@/stores/game'
import { animate } from 'animejs'

const router = useRouter()
const route = useRoute()
const game = useGameStore()
const { rounds, difficulty, genreName, current, remainingSeconds, plannedTitles } = storeToRefs(game)

// params
const totalRounds = computed(() => Number(route.query.rounds || rounds.value))
const diff = computed<Difficulty>(() => (route.query.difficulty as Difficulty) || difficulty.value)
const genreFromUrl = computed(() => String(route.query.genre || genreName.value))

// state
const loading = ref<boolean>(false)
const album = ref<AlbumMeta | null>(null)
const candidates = ref<string[]>([])
const correct = ref<string[]>([])
const slots = ref<number>(3)
const selected = ref<(string | null)[]>([])
const revealed = ref<boolean>(false)
const lastPoints = ref<number>(0)

// FX refs
const rootEl = ref<HTMLDivElement | null>(null)
const timerBarEl = ref<HTMLDivElement | null>(null)
const cardEl = ref<HTMLDivElement | null>(null)
const coverEl = ref<HTMLImageElement | null>(null)
const shineEl = ref<HTMLDivElement | null>(null)
const pointsEl = ref<HTMLSpanElement | null>(null)

// Keep arrays of buttons to target animations
const slotBtns = ref<HTMLButtonElement[]>([])
const candidateBtns = ref<HTMLButtonElement[]>([])
const setSlotBtn = useTemplateRef('setSlotBtn')
const setCandidateBtn = useTemplateRef('setCandidateBtn')

// timer
let interval: number | null = null
function startTimer() {
  game.setRemainingSeconds(game.timerFor(diff.value))
  if (interval) window.clearInterval(interval)
  interval = window.setInterval(() => {
    game.setRemainingSeconds(Math.max(0, remainingSeconds.value - 1))
    if (remainingSeconds.value <= 0) {
      stopTimer()
      onTimeout()
    }
  }, 1000)
}
function stopTimer() { if (interval) { window.clearInterval(interval); interval = null } }

const timerPct = computed(() => {
  const total = game.timerFor(diff.value)
  const pct = Math.max(0, Math.min(100, (remainingSeconds.value / total) * 100))
  return Number.isFinite(pct) ? pct : 0
})

watch(timerPct, (to, from) => {
  if (!timerBarEl.value) return
  animate(timerBarEl.value,{ width: to + '%', duration: 450, easing: 'easeOut' })
})

function ripple(e: MouseEvent) {
  const target = e.currentTarget as HTMLElement
  const r = document.createElement('span')
  r.className = 'pointer-events-none absolute inset-0 rounded-2xl'
  Object.assign(r.style, { background: 'radial-gradient(circle at var(--x) var(--y), rgba(255,255,255,.18), transparent 45%)', opacity: '0' })
  const rect = target.getBoundingClientRect()
  const x = ((e.clientX - rect.left) / rect.width) * 100 + '%'
  const y = ((e.clientY - rect.top) / rect.height) * 100 + '%'
  r.style.setProperty('--x', x)
  r.style.setProperty('--y', y)
  target.appendChild(r)
  animate(r, { opacity: [0, 1, 0], duration: 600, easing: 'easeOutQuad', complete: () => r.remove() })
}

function pop(el: Element | Element[]) {
  animate(el, { scale: [{ value: 0.96, duration: 80 }, { value: 1.04, duration: 140 }, { value: 1, duration: 140 }], easing: 'easeOutQuad' })
}

function shake(el: Element | Element[]) {
  animate(el, { translateX: [0, -6, 6, -4, 4, 0], duration: 400, easing: 'easeInOutSine' })
}

function glow(el: Element | Element[], color = 'rgba(34,197,94,.7)') {
  animate({
    targets: el,
    boxShadow: [
      '0 0 0 rgba(0,0,0,0)',
      `0 0 0 2px ${color}, 0 0 18px ${color}`,
      '0 0 0 rgba(0,0,0,0)'
    ],
    duration: 950,
    easing: 'easeOutQuad'
  })
}

function burst(x: number, y: number) {
  if (!rootEl.value) return
  const n = 18
  for (let i = 0; i < n; i++) {
    const dot = document.createElement('span')
    dot.className = 'pointer-events-none absolute h-1.5 w-1.5 rounded-full bg-white'
    Object.assign(dot.style, { left: x + 'px', top: y + 'px', opacity: '0.9' })
    rootEl.value.appendChild(dot)
    const angle = (Math.PI * 2 * i) / n
    const dx = Math.cos(angle) * (30 + Math.random() * 35)
    const dy = Math.sin(angle) * (30 + Math.random() * 35)
    animate(dot, {
      translateX: dx,
      translateY: dy,
      scale: [{ value: 1.2, duration: 120 }, { value: 0, duration: 380 }],
      opacity: [{ value: 1, duration: 80 }, { value: 0, duration: 420 }],
      duration: 500,
      easing: 'easeOutCubic',
      complete: () => dot.remove()
    })
  }
}

function resetRoundState() {
  revealed.value = false
  lastPoints.value = 0
  selected.value = Array.from({ length: slots.value }, () => null)
  // clean arrays (new refs collected on render)
  slotBtns.value = []
  candidateBtns.value = []
  startTimer()
  // entrance FX
  requestAnimationFrame(() => {
    if (cardEl.value) {
      animate(cardEl.value, { opacity: [0, 1], translateY: [-8, 0], duration: 500, easing: 'easeOutQuad' })
    }
  })
}

function isPicked(name: string) { return selected.value.includes(name) }
function nextEmptyIndex(): number | null { const i = selected.value.findIndex(s => !s); return i === -1 ? null : i }

function pickCandidate(name: string) {
  if (revealed.value || isPicked(name)) return
  const idx = nextEmptyIndex()
  if (idx === null) return
  selected.value[idx] = name
}

function pickCandidateFX(name: string, e: MouseEvent) {
  if (revealed.value || isPicked(name)) return
  const idx = nextEmptyIndex()
  if (idx === null) return
  // visual pop on slot + small burst at click
  pop(slotBtns.value[idx])
  ripple(e)
  const { clientX, clientY } = e
  burst(clientX, clientY)
  pickCandidate(name)
}

function clearSlot(idx: number) { if (!revealed.value) { selected.value[idx] = null; pop(slotBtns.value[idx]) } }

function computePoints(): number {
  const chosen = selected.value.filter(Boolean) as string[]
  const correctSet = new Set(correct.value)
  const correctCount = chosen.filter(s => correctSet.has(s)).length
  const orderMatches = correct.value.reduce((acc, val, i) => acc + (chosen[i] === val ? 1 : 0), 0)
  const slotsCount = correct.value.length
  const inclusionScore = slotsCount ? correctCount / slotsCount : 0
  const orderScore = slotsCount ? orderMatches / slotsCount : 0
  return Math.floor((0.7 * inclusionScore + 0.3 * orderScore) * 100)
}

async function fetchAlbum() {
  loading.value = true
  try {
    const seed = plannedTitles.value[(current.value - 1)]
    let data: any

    if (seed && seed.title && seed.artist) {
      const params = new URLSearchParams({ title: seed.title, artist: seed.artist, genre: genreFromUrl.value })
      const res = await fetch(`/api/discogs/by_title?${params.toString()}`, { headers: { Accept: 'application/json' } })
      if (res.ok) {
        data = await res.json()
      } else {
        data = await (await fetch(`/api/discogs/random_album?genre=${encodeURIComponent(genreFromUrl.value)}`, { headers: { Accept: 'application/json' } })).json()
      }
    } else {
      data = await (await fetch(`/api/discogs/random_album?genre=${encodeURIComponent(genreFromUrl.value)}`, { headers: { Accept: 'application/json' } })).json()
    }

    album.value = {
      title: data.album?.title,
      artist: data.album?.artist,
      year: data.album?.year,
      cover: data.album?.cover,
      uri: data.album?.uri
    }
    slots.value = Number(data.gameplay?.slots || 3)
    correct.value = Array.isArray(data.gameplay?.correct_styles) ? data.gameplay.correct_styles : []
    candidates.value = Array.isArray(data.gameplay?.candidates) ? data.gameplay.candidates : []
    resetRoundState()
  } catch (e) {
    console.error(e)
    album.value = { title: 'Erreur', artist: [], year: null, cover: null, uri: null }
    slots.value = 3
    correct.value = []
    candidates.value = []
    resetRoundState()
  } finally {
    loading.value = false
  }
}

function submit() {
  if (revealed.value) return
  stopTimer()
  revealed.value = true
  const pts = computePoints()
  lastPoints.value = pts
  game.addScore(pts)
}

function submitFX(e: MouseEvent) {
  if (revealed.value) return
  submit()
  // score count-up & slot feedback
  requestAnimationFrame(() => {
    const chosen = selected.value.filter(Boolean) as string[]
    slotBtns.value.forEach((btn, i) => {
      const isOk = !!chosen[i] && chosen[i] === correct.value[i]
      if (isOk) glow(btn)
      else if (chosen[i]) shake(btn)
    })
    if (pointsEl.value) {
      animate(pointsEl.value, {
        innerHTML: [0, lastPoints.value],
        round: 1,
        duration: 900,
        easing: 'easeOutCubic'
      })
    }
    // celebratory burst from the Validate button
    burst((e as MouseEvent).clientX, (e as MouseEvent).clientY)
  })
}

function onTimeout() { if (!revealed.value) submit() }

function next() {
  if (current.value >= totalRounds.value) {
    game.endGame()
    router.push({ name: 'setup' })
    return
  }
  game.nextRound()
  fetchAlbum()
}

// subtle parallax/shine on cover
function bindCoverParallax() {
  const el = coverEl.value
  const shine = shineEl.value
  if (!el || !shine) return
  const onMove = (e: MouseEvent) => {
    const rect = el.getBoundingClientRect()
    const cx = e.clientX - rect.left
    const cy = e.clientY - rect.top
    const mx = (cx / rect.width - 0.5) * 10
    const my = (cy / rect.height - 0.5) * 10
    animate(el, { rotateY: mx, rotateX: -my, duration: 250, easing: 'easeOutQuad' })
    animate(shine, { opacity: 1, translateX: mx * 1.2, translateY: -my * 1.2, duration: 250, easing: 'easeOutQuad' })
  }
  const onLeave = () => {
    animate([el, shine], { rotateX: 0, rotateY: 0, translateX: 0, translateY: 0, opacity: 0, duration: 350, easing: 'easeOutQuad' })
  }
  el.addEventListener('mousemove', onMove)
  el.addEventListener('mouseleave', onLeave)
}

onMounted(() => {
  rounds.value = totalRounds.value
  difficulty.value = diff.value
  genreName.value = genreFromUrl.value
  if (!game.isPlaying) game.startGame()
  fetchAlbum()
  bindCoverParallax()
})

onBeforeUnmount(() => stopTimer())
</script>

<style scoped>
/***** Optional: nicer scroll for candidate overflow *****/
:deep(.candidate-btn) { will-change: transform; }
</style>
