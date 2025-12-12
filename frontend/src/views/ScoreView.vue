<template>
  <div class="max-w-3xl mx-auto p-6">
    <div class="bg-white rounded-2xl shadow p-6 space-y-4">
      <h2 class="text-2xl font-bold">Résultats</h2>

      <div class="divide-y">
        <div v-for="r in results" :key="r.round" class="py-3">
          <div class="flex items-center justify-between">
            <div class="text-sm">
              <div class="font-semibold">Manche {{ r.round }}</div>
              <div class="text-slate-600">
                {{ Array.isArray(r.album.artist) ? r.album.artist.join(', ') : r.album.artist }} — {{ r.album.title }}
                <span v-if="r.album.year">({{ r.album.year }})</span>
              </div>
              <div class="text-slate-500 mt-1">
                Correct : {{ r.correct.join(' → ') }}<br>
                Ton choix : {{ r.selected.join(' → ') || '—' }}
              </div>
            </div>
            <div class="text-right font-bold text-slate-900">
              +{{ r.points }}
            </div>
          </div>
        </div>
      </div>

      <div class="pt-4 flex items-center justify-between">
        <div class="text-lg">
          Score total :
          <span class="font-extrabold">{{ score }} / {{ maxScore }}</span>
        </div>

        <router-link
          to="/"
          class="bg-indigo-600 text-white px-4 py-2 rounded-lg hover:bg-indigo-700 transition">
          Rejouer
        </router-link>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { useGame } from '../composables/useGame'
const { results, score, maxScore } = useGame()
</script>
