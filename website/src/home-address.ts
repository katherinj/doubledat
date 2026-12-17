/** Unknown addresses get the home page, so show the home address too. Keeps campaign tags and section links. */
export function showHomeAddress() {
  const { pathname, search, hash } = window.location;
  if (pathname !== "/") window.history.replaceState(null, "", `/${search}${hash}`);
}
