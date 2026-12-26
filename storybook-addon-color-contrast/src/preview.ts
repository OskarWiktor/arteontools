import { addons } from 'storybook/preview-api';
import { PARAMETER, REQUEST_EVENT, RESULTS_EVENT } from './constants';
import { measurePairs } from './measurePairs';
import type { ColorContrastParameters } from './types';

interface StoryContext {
  canvasElement: unknown;
  parameters: Record<string, unknown>;
  viewMode?: string;
}

const systemTheme = window.matchMedia('(prefers-color-scheme: dark)');
const styleObserver = new MutationObserver(scheduleReport);

let current: { parameters: ColorContrastParameters; canvas: Element } | null = null;
let isScheduled = false;

function report() {
  isScheduled = false;
  if (!current) return;
  const { parameters, canvas } = current;
  addons.getChannel().emit(RESULTS_EVENT, measurePairs(parameters, canvas.firstElementChild ?? canvas));
}

/** A theme switch often changes several attributes at once, so wait until they are all set. */
function scheduleReport() {
  if (isScheduled) return;
  isScheduled = true;
  setTimeout(report, 50);
}

function watchStyles(canvas: Element) {
  styleObserver.disconnect();
  for (let element: Element | null = canvas; element; element = element.parentElement) {
    styleObserver.observe(element, { attributes: true });
  }
  // Vite and webpack replace the style elements in the head after an edit of a CSS file.
  styleObserver.observe(document.head, { childList: true, characterData: true, subtree: true });
  if (canvas.firstElementChild) styleObserver.observe(canvas.firstElementChild, { attributes: true });
}

systemTheme.addEventListener('change', scheduleReport);
addons.ready().then((channel) => channel.on(REQUEST_EVENT, scheduleReport));

/** Runs after every render, also after a change of a toolbar global such as the theme. */
function measureAfterRender(story: () => unknown, { canvasElement, parameters, viewMode }: StoryContext) {
  const options = parameters[PARAMETER] as ColorContrastParameters | undefined;
  if (viewMode !== 'docs' && canvasElement instanceof Element && Array.isArray(options?.pairs)) {
    current = { parameters: options, canvas: canvasElement };
    requestAnimationFrame(() => {
      watchStyles(canvasElement);
      scheduleReport();
    });
  }
  return story();
}

export const decorators = [measureAfterRender];
