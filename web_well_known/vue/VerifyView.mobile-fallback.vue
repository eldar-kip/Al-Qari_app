<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import userApi from '@/services/userApi'
import IconError from '@/components/icons/IconError.vue'

// Replace with real store URLs once published.
const APP_STORE_URL = 'https://apps.apple.com/app/idREPLACE_WITH_APP_STORE_ID'
const GOOGLE_PLAY_URL =
  'https://play.google.com/store/apps/details?id=com.alqari.al_qari_mobile'

const { t } = useI18n()
const route = useRoute()

const isLoading = ref(false)
const errorMessage = ref('')
const token = computed(() => {
  const raw = route.query.token
  return typeof raw === 'string' ? raw.trim() : ''
})

type MobilePlatform = 'ios' | 'android' | null

function detectMobilePlatform(): MobilePlatform {
  if (typeof navigator === 'undefined') return null
  const ua = navigator.userAgent || ''
  if (/android/i.test(ua)) return 'android'
  if (/iPhone|iPad|iPod/i.test(ua)) return 'ios'
  // iPadOS 13+ desktop UA heuristic
  if (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1) {
    return 'ios'
  }
  return null
}

const mobilePlatform = ref<MobilePlatform>(detectMobilePlatform())
const isMobile = computed(() => mobilePlatform.value !== null)

const appDeepLink = computed(() => {
  if (!token.value) return 'al-qari://auth/verify'
  return `al-qari://auth/verify?token=${encodeURIComponent(token.value)}`
})

async function verifyInBrowser() {
  if (!token.value) {
    errorMessage.value = t('verify.tokenMissing')
    return
  }

  isLoading.value = true
  errorMessage.value = ''

  try {
    const data = await userApi.verifyMagicLink(token.value)
    localStorage.setItem('access_token', data.access_token)
    localStorage.setItem('user_id', data.user_id)
    window.location.href = '/'
  } catch {
    errorMessage.value = t('verify.linkInvalid')
  } finally {
    isLoading.value = false
  }
}

onMounted(() => {
  if (!token.value) {
    errorMessage.value = t('verify.tokenMissing')
    return
  }

  // On desktop browsers, verify immediately as before.
  // On mobile browsers (e.g. app not installed or Outlook Safe Links wrapper),
  // do NOT auto-consume the one-time token before the user taps "Open in App".
  if (!isMobile.value) {
    void verifyInBrowser()
  }
})
</script>

<template>
  <div class="min-h-[70vh] flex items-center justify-center px-4">
    <div
      class="max-w-md w-full bg-bg-surface border border-border-theme/30 rounded-2xl shadow-sm p-8 text-center"
    >
      <div v-if="isLoading" class="flex flex-col items-center py-4">
        <div
          class="w-10 h-10 border-3 border-primary/20 border-t-primary rounded-full animate-spin mb-5"
        ></div>
        <h2 class="text-xl font-bold text-text-base mb-2">{{ $t('verify.verifying') }}</h2>
        <p class="text-sm text-text-base/60">{{ $t('verify.loadingDesc') }}</p>
      </div>

      <div v-else-if="errorMessage" class="flex flex-col items-center py-2">
        <div
          class="w-12 h-12 rounded-full bg-text-red/10 text-text-red flex items-center justify-center mb-4"
        >
          <IconError class="w-6 h-6" />
        </div>

        <h2 class="text-xl font-bold text-text-base mb-2">{{ $t('verify.errorTitle') }}</h2>
        <p class="text-sm text-text-base/70 mb-6">{{ errorMessage }}</p>

        <router-link
          to="/login"
          class="w-full py-3 px-4 bg-primary text-text-base font-medium rounded-xl hover:opacity-90 active:scale-[0.98] transition-all inline-block"
        >
          {{ $t('verify.tryAgain') }}
        </router-link>
      </div>

      <!-- Mobile fallback banner (shown when opened in mobile browser or via Outlook Safe Links) -->
      <div v-else-if="isMobile && token" class="flex flex-col items-center py-2">
        <h2 class="text-xl font-bold text-text-base mb-2">Вход в Al-Qari</h2>
        <p class="text-sm text-text-base/70 mb-6">
          Откройте ссылку в мобильном приложении для мгновенного входа или продолжите в браузере.
        </p>

        <a
          :href="appDeepLink"
          class="w-full py-3 px-4 bg-primary text-text-base font-semibold rounded-xl hover:opacity-90 active:scale-[0.98] transition-all inline-block mb-3"
        >
          Открыть в приложении
        </a>

        <button
          type="button"
          class="w-full py-3 px-4 border border-border-theme/40 text-text-base font-medium rounded-xl hover:bg-bg-main/40 transition-all mb-6"
          @click="verifyInBrowser"
        >
          Продолжить в браузере
        </button>

        <div class="w-full border-t border-border-theme/20 pt-4">
          <p class="text-xs text-text-base/60 mb-3">Ещё не установлено приложение?</p>
          <div class="flex flex-col sm:flex-row gap-2 justify-center">
            <a
              v-if="mobilePlatform === 'ios'"
              :href="APP_STORE_URL"
              target="_blank"
              rel="noopener noreferrer"
              class="flex-1 py-2.5 px-3 text-sm font-medium rounded-xl border border-border-theme/40 text-text-base hover:bg-bg-main/40 transition-all"
            >
              Скачать в App Store
            </a>
            <a
              v-if="mobilePlatform === 'android'"
              :href="GOOGLE_PLAY_URL"
              target="_blank"
              rel="noopener noreferrer"
              class="flex-1 py-2.5 px-3 text-sm font-medium rounded-xl border border-border-theme/40 text-text-base hover:bg-bg-main/40 transition-all"
            >
              Скачать в Google Play
            </a>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
