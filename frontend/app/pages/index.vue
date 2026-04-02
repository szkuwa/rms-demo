<script setup lang="ts">
useHead({
  title: 'Strona główna',
})
</script>

<template>
  <section class="space-y-4">
    <h1 class="text-3xl font-semibold">System rezerwacji</h1>
    <p class="text-slate-600">
      Przykładowa aplikacja z formularzem rezerwacji zasobów.
    </p>

    <NuxtLink to="/bookings/create" class="inline-block">
      <Button>
        Utwórz nową rezerwację
      </Button>
    </NuxtLink>
  </section>
</template>
