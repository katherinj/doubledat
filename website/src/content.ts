// Every string on the page. Short on purpose: big type, few words. Voice from DD-UXD-001 section 13.

export const header = {
  status: "Coming soon",
};

export const hero = {
  titleStart: "Better dates come in",
  titleHighlight: "pairs.",
  subtitle: "Grab a friend, match with another pair, and plan a night out together.",
};

export const statement = {
  lineOne: "You bring a friend.",
  lineTwo: "They bring a friend.",
};

export const steps = {
  title: "How it works",
  items: [
    { title: "Grab a friend.", body: "Make a duo with your best friend, roommate or gym buddy." },
    { title: "Like as a team.", body: "Either of you can like. Your friend has 24 hours to veto." },
    { title: "Meet as four.", body: "Like each other back and plan the night in one group chat." },
  ],
};

export const promises = {
  title: "Any pair of friends. No third wheels.",
  items: [
    "Any mix of genders and orientations.",
    "You only see duos where it works for everyone.",
    "Your friend always gets a say.",
    "Not dating? Turn on group hangs.",
    "Report or block in one tap.",
  ],
};

export const closing = {
  title: "See you two soon.",
  body: "Coming soon to iPhone and Android.",
};

export const footer = {
  copyright: (year: number) => `© ${year} Double Dat`,
  privacy: "Privacy",
};

export const privacy = {
  homeLabel: "Double Dat home",
  title: "Privacy notice",
  updated: "Last updated December 15, 2026",
  intro: "This notice covers the doubledat.co website. The app isn't out yet and will have its own.",
  sections: [
    {
      title: "What we collect",
      body: [
        "We use Google Analytics to see how many people visit and how they found us. It records the page you open, the site that sent you, whether you scroll to the end, links you follow to other sites, and your browser and device type. Your browser also sends Google your IP address, which is used to estimate your general location.",
        "There are no forms or accounts here, so we never ask for your name, email or dating preferences. Advertising features are turned off.",
        "Cloudflare hosts this site, so it handles your IP address to deliver the page to you.",
      ],
    },
    {
      title: "Cookies",
      body: [
        "Google Analytics sets two cookies, _ga and one starting with _ga_. They tell visits apart and last up to two years. This privacy page doesn't load Google Analytics.",
      ],
    },
    {
      title: "How long it's kept",
      body: ["Google Analytics deletes data about individual visits after 14 months at most. We keep totals, like visits per month, for longer."],
    },
    {
      title: "How to opt out",
      body: [
        "Block or delete cookies for doubledat.co in your browser settings, or install Google's opt-out add-on. The site works the same either way.",
      ],
    },
  ],
  contact: {
    title: "Questions",
    body: "Email us about this notice or your data:",
    email: "privacy@doubledat.co",
  },
  linksTitle: "More from Google",
  links: [
    {
      label: "How Google uses information from sites that use its services",
      href: "https://policies.google.com/technologies/partner-sites",
    },
    { label: "Google Analytics opt-out add-on", href: "https://tools.google.com/dlpage/gaoptout" },
  ],
};
