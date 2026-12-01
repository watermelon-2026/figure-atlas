(function () {
  "use strict";

  const version = Number(document.querySelector('meta[name="figure-atlas-version"]')?.content);
  if (!Number.isSafeInteger(version) || version < 1 || typeof fetch !== "function") return;

  const refreshParam = "_atlas_update";
  const entryUrl = new URL(location.href);
  const refreshTarget = entryUrl.searchParams.get(refreshParam);
  const arrivedFromRefresh = refreshTarget !== null;
  const startedAt = Date.now();

  // Keep the refresh token out of shared URLs and preserve search and figure state.
  if (arrivedFromRefresh) {
    entryUrl.searchParams.delete(refreshParam);
    try { history.replaceState(history.state, "", entryUrl.href); } catch (_) {}
  }

  let checking = false;
  let navigating = false;
  const nonce = () => Date.now().toString(36) + "-" + Math.random().toString(36).slice(2);

  async function checkVersion() {
    if (checking || navigating || document.hidden) return;
    // A cache may have served the old homepage again during a deployment.
    if (Number(refreshTarget?.split(".")[0]) > version && Date.now() - startedAt < 15000) return;

    checking = true;
    const controller = typeof AbortController === "function" ? new AbortController() : null;
    const timeout = controller ? setTimeout(() => controller.abort(), 6000) : null;
    try {
      const manifest = new URL("version.json", entryUrl);
      manifest.searchParams.set("_", nonce());
      const response = await fetch(manifest, {cache: "no-store", signal: controller?.signal});
      if (!response.ok) return;
      const release = await response.json();
      if (!Number.isSafeInteger(release?.version) || release.version <= version || document.hidden) return;

      const destination = new URL(location.href);
      destination.searchParams.set(refreshParam, release.version + "." + nonce());
      location.replace(destination.href);
      navigating = true;
    } catch (_) {
      // Keep the current gallery usable when the check is unavailable.
    } finally {
      if (timeout !== null) clearTimeout(timeout);
      checking = false;
    }
  }

  document.addEventListener("visibilitychange", checkVersion);
  window.addEventListener("pageshow", (event) => {
    if (event.persisted) checkVersion();
  });
  window.addEventListener("focus", checkVersion);
  window.addEventListener("online", checkVersion);
  if (!arrivedFromRefresh) checkVersion();
})();
