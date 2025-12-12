<script setup lang="ts">
import type { AlbumMeta } from '../composables/useGame'
defineProps<{ album: AlbumMeta | null }>()
</script>

<template>
  <div class="flex flex-col items-center text-center">
    <img
      v-if="album?.cover"
      :src="album.cover"
      alt="Album cover"
      class="rounded-2xl shadow-lg w-64 h-64 object-cover mb-4"
    />
    <h2 class="text-xl font-bold">{{ album?.title || 'Album' }}</h2>
    <p class="text-slate-600">
      {{ Array.isArray(album?.artist) ? album?.artist?.join(', ') : album?.artist }}
      <span v-if="album?.year">— {{ album?.year }}</span>
    </p>
    <p class="text-xs text-slate-500">
      <a v-if="album?.uri" :href="album.uri" target="_blank" class="underline">Voir sur Discogs</a>
    </p>
  </div>
</template>

<style scoped></style>
