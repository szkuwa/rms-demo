<script setup lang="ts">
const route = useRoute()

useHead({
  title: 'Rezerwacja utworzona',
})

const resource = computed(() => route.query.resource as string || 'Nieznany zasób')
const start = computed(() => route.query.start as string || '')
const end = computed(() => route.query.end as string || '')
const customer = computed(() => route.query.customer as string || '')
const id = computed(() => route.query.id as string || '')
</script>

<template>
  <section class="space-y-4">
    <h1 class="text-2xl font-semibold">Rezerwacja utworzona</h1>

    <div class="rounded-lg border bg-white p-4 space-y-2">
      <p>
        Rezerwacja dla <span class="font-medium">{{ customer }}</span> została pomyślnie utworzona.
      </p>
      <p>
        Zasób: <span class="font-medium">{{ resource }}</span>
      </p>
      <p v-if="start && end">
        Termin:
        <span class="font-medium">
          {{ start }} &ndash; {{ end }}
        </span>
      </p>
      <p v-if="id">
        ID rezerwacji: <span class="font-mono text-sm">{{ id }}</span>
      </p>
    </div>

    <div class="flex gap-3">
      <NuxtLink to="/bookings/create">
        <Button variant="outline">
          Dodaj kolejną
        </Button>
      </NuxtLink>
      <NuxtLink to="/">
        <Button>
          Wróć na stronę główną
        </Button>
      </NuxtLink>
    </div>
  </section>
</template>
