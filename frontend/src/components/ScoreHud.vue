<template>
  <div class="w-full">
    <div class="flex justify-between text-sm text-slate-600 mb-1">
      <span>Score</span>
      <span>{{ score }} / {{ maxScore }}</span>
    </div>
    <div class="h-2 w-full bg-slate-200 rounded-full overflow-hidden">
      <div class="h-full bg-emerald-600 transition-all" :style="{ width: percent + '%' }"></div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed } from 'vue'

const props = defineProps<{ score: number; maxScore: number }>()
const percent = computed(() => {
  if (!props.maxScore) return 0
  return Math.min(100, Math.round((props.score / props.maxScore) * 100))
})
</script>
