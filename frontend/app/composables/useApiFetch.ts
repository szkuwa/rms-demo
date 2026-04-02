import { useFetch, useRuntimeConfig } from '#app'

export const useApiFetch: typeof useFetch = (request, options?: any) => {
    const config = useRuntimeConfig()

    return useFetch(request, {
        baseURL: config.public.apiBaseUrl as string,
        ...options,
    })
}