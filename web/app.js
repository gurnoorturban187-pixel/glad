const $ = (id) => document.getElementById(id);
const STORAGE_KEY = "golem-web-demo-v1";
const defaults = { focusTotal: 0, repTotal: 0, quests: [false, false, false] };
let saved = {};
try { saved = JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}") || {}; } catch { saved = {}; }
const state = { ...defaults, ...saved, quests: Array.isArray(saved.quests) ? saved.quests.slice(0, 3) : defaults.quests };
let duration = 25 * 60;
let remaining = duration;
let interval = null;
let sessionReps = 0;

function persist() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  renderStats();
}
function renderStats() {
  $("focusTotal").textContent = state.focusTotal;
  $("repTotal").textContent = state.repTotal;
  $("questTotal").textContent = state.quests.filter(Boolean).length;
  $("questProgress").textContent = state.quests.filter(Boolean).length + " / 3";
  document.querySelectorAll("[data-quest]").forEach((input) => {
    input.checked = Boolean(state.quests[Number(input.dataset.quest)]);
  });
}
function renderTimer() {
  const mins = Math.floor(remaining / 60).toString().padStart(2, "0");
  const secs = (remaining % 60).toString().padStart(2, "0");
  $("timer").textContent = mins + ":" + secs;
}
function stopTimer() {
  if (interval) clearInterval(interval);
  interval = null;
  $("startBtn").textContent = "Resume focus";
}
function completeTimer() {
  stopTimer();
  state.focusTotal += Math.round(duration / 60);
  persist();
  $("timerStatus").textContent = "Session complete. Nice work taking that time for yourself.";
  $("startBtn").textContent = "Start another";
}
$("startBtn").addEventListener("click", () => {
  if (interval) { stopTimer(); $("timerStatus").textContent = "Paused. Resume whenever you're ready."; return; }
  if (remaining === 0) { remaining = duration; renderTimer(); }
  $("startBtn").textContent = "Pause";
  $("timerStatus").textContent = "Focus session in progress.";
  interval = setInterval(() => {
    remaining -= 1;
    renderTimer();
    if (remaining <= 0) { remaining = 0; renderTimer(); completeTimer(); }
  }, 1000);
});
$("resetBtn").addEventListener("click", () => {
  stopTimer(); remaining = duration; renderTimer();
  $("startBtn").textContent = "Start focus";
  $("timerStatus").textContent = "A little focused time goes a long way.";
});
document.querySelectorAll("[data-minutes]").forEach((button) => button.addEventListener("click", () => {
  stopTimer(); duration = Number(button.dataset.minutes) * 60; remaining = duration; renderTimer();
  document.querySelectorAll("[data-minutes]").forEach((item) => item.classList.toggle("selected", item === button));
  $("startBtn").textContent = "Start focus";
  $("timerStatus").textContent = "Choose a comfortable focus block.";
}));
document.querySelectorAll("[data-quest]").forEach((input) => input.addEventListener("change", () => {
  state.quests[Number(input.dataset.quest)] = input.checked;
  persist();
}));
function changeReps(amount) {
  sessionReps = Math.max(0, sessionReps + amount);
  $("sessionReps").textContent = sessionReps;
  state.repTotal = Math.max(0, state.repTotal + amount);
  persist();
}
$("plusRep").addEventListener("click", () => changeReps(1));
$("minusRep").addEventListener("click", () => changeReps(-1));
renderStats();
renderTimer();