<script setup lang="ts">
import { ref, computed } from 'vue'
import { navigateTo } from '#app'
import { Select, SelectTrigger, SelectContent, SelectItem, SelectValue } from '@/components/ui/select'
import { Input } from '@/components/ui/input'
import { Button } from '@/components/ui/button'

type Resource = { id: number; name: string }

useHead({
  title: 'Nowa rezerwacja',
})

const selectedResourceId = ref<number | null>(null)
const startAt = ref('')
const endAt = ref('')
const customerName = ref('')

const isSubmitting = ref(false)
const errorMessage = ref<string | null>(null)

const { data: resources, error: resourcesError } = await useApiFetch<Resource[]>('/resources')

const isFormValid = computed(
    () => !!selectedResourceId.value && !!startAt.value && !!endAt.value && !!customerName.value,
)

const handleSubmit = async () => {
  errorMessage.value = null
  isSubmitting.value = true

  const { data, error } = await useApiFetch('/bookings', {
    method: 'POST',
    body: {
      resource_id: selectedResourceId.value,
      start_at: startAt.value,
      end_at: endAt.value,
      customer_name: customerName.value,
    },
    server: false,
  })

  isSubmitting.value = false

  if (error.value) {
    const status = (error.value as any).status
    const response: any = (error.value as any).data

    if (status === 409) {
      errorMessage.value = response?.message ?? 'Wybrany termin jest już zajęty.'
    } else if (status === 422) {
      errorMessage.value = response?.message ?? 'Nieprawidłowe dane formularza.'
    } else {
      errorMessage.value = 'Wystąpił nieoczekiwany błąd. Spróbuj ponownie.'
    }

    return
  }

  // sukces - redirect na stronę success z parametrami
  const booking = data.value as any
  await navigateTo({
    path: '/bookings/success',
    query: {
      resource: resources.value?.find((r) => r.id === selectedResourceId.value)?.name ?? '',
      start: startAt.value,
      end: endAt.value,
      customer: customerName.value,
      id: booking?.id ?? '',
    },
  })
}
</script>

<template>
  <section class="space-y-6">
    <h1 class="text-2xl font-semibold">Nowa rezerwacja</h1>

    <form class="space-y-6" @submit.prevent="handleSubmit">
      <div class="space-y-2">
        <label class="text-sm font-medium">Zasób</label>
        <Select v-model="selectedResourceId">
          <SelectTrigger class="w-full">
            <SelectValue placeholder="Wybierz zasób" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem
                v-for="resource in resources"
                :key="resource.id"
                :value="resource.id"
            >
              {{ resource.name }}
            </SelectItem>
          </SelectContent>
        </Select>
      </div>

      <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div class="space-y-2">
          <label class="text-sm font-medium">Od</label>
          <Input v-model="startAt" type="datetime-local" />
        </div>
        <div class="space-y-2">
          <label class="text-sm font-medium">Do</label>
          <Input v-model="endAt" type="datetime-local" />
        </div>
      </div>

      <div class="space-y-2">
        <label class="text-sm font-medium">Nazwa klienta</label>
        <Input v-model="customerName" type="text" placeholder="Jan Kowalski" />
      </div>

      <p v-if="errorMessage" class="text-sm text-red-600">
        {{ errorMessage }}
      </p>

      <p v-if="resourcesError" class="text-sm text-red-600">
        Nie udało się załadować listy zasobów.
      </p>

      <Button
          type="submit"
          :disabled="!isFormValid || isSubmitting"
      >
        <span v-if="!isSubmitting">Zarezerwuj</span>
        <span v-else>Wysyłanie...</span>
      </Button>
    </form>
  </section>
</template>
