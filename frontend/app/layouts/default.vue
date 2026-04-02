<template>
  <div class="min-h-screen bg-slate-50">
    <header class="border-b bg-white">
      <div class="max-w-4xl mx-auto px-4 py-3 flex items-center justify-between">
        <NuxtLink to="/" class="font-semibold">
          RMS Demo
        </NuxtLink>
        <nav class="flex gap-4 text-sm">
          <NuxtLink to="/bookings/create" class="hover:underline">
            Nowa rezerwacja
          </NuxtLink>
        </nav>
      </div>
    </header>

    <main class="max-w-4xl mx-auto px-4 py-8">
      <slot />
    </main>
  </div>
</template>