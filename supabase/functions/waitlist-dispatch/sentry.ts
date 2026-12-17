import type { ErrorEvent } from "@sentry/deno";

/**
 * Last check before an event leaves for Sentry: drop anything that could identify a person or a device.
 * waitlist-dispatch only sends fixed problem codes, so this is a second line of defence.
 */
export function scrubSentryEvent(event: ErrorEvent): ErrorEvent {
  delete event.user;
  delete event.request;
  delete event.server_name;
  delete event.breadcrumbs;
  delete event.extra;
  return event;
}
