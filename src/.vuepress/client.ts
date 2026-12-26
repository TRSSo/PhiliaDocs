import { defineClientConfig, withoutScrollRestoration } from "vuepress/client"

function findActivePageHashElement(hash: string): HTMLElement | null {
  if (!hash || typeof document === "undefined") return null
  const rawId = hash.slice(1)
  if (!rawId) return null
  let el = document.getElementById(rawId)
  if (!el) {
    try {
      el = document.getElementById(decodeURIComponent(rawId))
    } catch {
      el = null
    }
  }
  if (el && el.closest(".fade-in-up-leave-active")) return null
  return el
}

export default defineClientConfig({
  enhance({ router }) {
    // vuepress-theme-hope 2.0.0-rc.112 遗留的 router.options.scrollBehavior
    // 不识别 VuePress 2.0.0-rc.33+ 的 withoutScrollRestoration 标记，
    // 导致 @vuepress/plugin-active-header-links 在滚动跨越小标题同步 URL hash 时
    // 每次都会触发 scrollBehavior({ el: to.hash })，把当前小标题强制吸附到视口顶部。
    // 移除后统一交由 VuePress 内置的 vue-router/experimental ScrollRestoration 接管。
    delete router.options.scrollBehavior

    if (typeof window === "undefined") return

    let pendingCrossPageHash = ""
    let pendingCrossPagePath = ""
    let pendingObserver: MutationObserver | null = null
    let pendingTimer: ReturnType<typeof setTimeout> | null = null

    const clearPending = () => {
      pendingCrossPageHash = ""
      pendingCrossPagePath = ""
      if (pendingObserver) {
        pendingObserver.disconnect()
        pendingObserver = null
      }
      if (pendingTimer) {
        clearTimeout(pendingTimer)
        pendingTimer = null
      }
    }

    const origPush = router.push.bind(router)
    const origReplace = router.replace.bind(router)

    const wrapNavigate =
      (method: "push" | "replace", fn: typeof router.push): typeof router.push =>
      to => {
        const resolved = router.resolve(to)
        const cur = router.currentRoute.value
        if (
          method === "replace" &&
          pendingCrossPageHash &&
          resolved.path === cur.path &&
          resolved.hash !== pendingCrossPageHash
        ) {
          return Promise.resolve()
        }
        if (resolved.hash && cur.matched.length > 0 && resolved.path !== cur.path) {
          clearPending()
          pendingCrossPageHash = resolved.hash
          pendingCrossPagePath = resolved.path
          return fn(
            withoutScrollRestoration({
              path: resolved.path,
              query: resolved.query,
              hash: resolved.hash,
              state: typeof to === "object" && "state" in to ? to.state : undefined,
            }),
          )
        }
        return fn(to)
      }

    router.push = wrapNavigate("push", origPush)
    router.replace = wrapNavigate("replace", origReplace)
    router.onError(() => clearPending())

    router.afterEach((to, _from, failure) => {
      if (
        failure ||
        !pendingCrossPageHash ||
        to.path !== pendingCrossPagePath ||
        to.hash !== pendingCrossPageHash
      ) {
        clearPending()
        return
      }
      const targetHash = pendingCrossPageHash
      const tryScroll = (): boolean => {
        const el = findActivePageHashElement(targetHash)
        if (!el) return false
        clearPending()
        el.scrollIntoView({ behavior: "instant", block: "start" })
        return true
      }
      if (tryScroll()) return
      pendingObserver = new MutationObserver(() => {
        tryScroll()
      })
      pendingObserver.observe(document.body, { childList: true, subtree: true })
      pendingTimer = setTimeout(() => {
        if (pendingCrossPageHash === targetHash) {
          clearPending()
          window.scrollTo({ top: 0, left: 0, behavior: "instant" })
        }
      }, 1200)
    })
  },
})
