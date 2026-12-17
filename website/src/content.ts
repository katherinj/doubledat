// Every string on the page. Short on purpose: big type, few words. Voice from DD-UXD-001 section 13.

export const header = {
  homeLabel: "Double Dat home",
  navLabel: "On this page",
  links: [
    { label: "How it works", href: "#how-it-works" },
    { label: "Why duos", href: "#why-duos" },
    { label: "Where", href: "#where" },
  ],
  button: "Join the waitlist",
};

export const hero = {
  date: "Coming February 2027",
  title: ["Connections", "come in pairs."],
  subtitle: "The double dating app for you and your bestie. Match with another pair of friends and make it a double.",
};

export const waitlist = {
  email: {
    label: "Email",
    placeholder: "you@email.com",
    error: "Check your email address. It should look like you@email.com.",
  },
  next: "Next",
  stepOne: "Step 1 of 2 · Choose your area next.",
  title: "Where would you use Double Dat?",
  stepTwo: { short: "2 / 2", full: "Step 2 of 2" },
  edit: "Edit",
  editLabel: "Edit your email",
  state: { label: "State", placeholder: "Select state", error: "Pick your state, or Other if it isn't listed." },
  customState: {
    label: "Which state or region?",
    placeholder: "e.g. Connecticut",
    error: "Tell us your state or region.",
  },
  city: { label: "City or borough", placeholder: "Select city" },
  customCity: { label: "City or town", placeholder: "Enter your city or town" },
  platform: {
    label: "Which phone do you use?",
    placeholder: "Select phone",
    options: [
      { value: "ios", label: "iPhone" },
      { value: "android", label: "Android" },
      { value: "both", label: "Both" },
    ],
  },
  referral: {
    label: "How did you hear about us?",
    placeholder: "Select source",
    options: [
      { value: "tiktok", label: "TikTok" },
      { value: "instagram", label: "Instagram" },
      { value: "facebook", label: "Facebook" },
      { value: "snapchat", label: "Snapchat" },
      { value: "reddit", label: "Reddit" },
      { value: "youtube", label: "YouTube" },
      { value: "google", label: "Google search" },
      { value: "friend", label: "A friend" },
      { value: "college", label: "College or university" },
      { value: "event", label: "Event" },
      { value: "flyer", label: "Flyer or QR code" },
      { value: "advertisement", label: "Online advertisement" },
      { value: "other", label: "Other" },
    ],
  },
  adult: { label: "I'm 18 or older.", error: "Double Dat is for ages 18 and up. Check this box to join." },
  consent: {
    label: "Email me when Double Dat launches in my state. I can unsubscribe anytime.",
    error: "Check this box so we can email you at launch.",
  },
  button: "Save my spot",
  privacy: "Privacy notice",
  newTab: "(opens in a new tab)",
  fix: "Almost there! Fix the answers marked above.",
  sending: "Saving your spot...",
  sent: "Almost there! Check your email and tap the link to save your spot.",
  failed: "That didn't go through. Your answers are still here, so try again in a minute.",
  notOpen: "The waitlist isn't open yet, so we didn't save anything you entered. Come back soon!",
} as const;

export const share = {
  button: "Send to your bestie",
  title: "Double Dat",
  text: "Be my plus one on Double Dat? Join the waitlist with me.",
  url: "https://doubledat.co",
  copied: "Link copied!",
  failed: "Send them to doubledat.co",
};

export const phone = {
  label: "The Double Dat app showing a duo, Michelle and Kat, with buttons to pass or like them.",
  friends: [
    { name: "Michelle", age: 24 },
    { name: "Kat", age: 25 },
  ],
  /** One is picked at random each time the page loads. */
  bios: [
    "The groupchat needs new characters",
    "Dating for the plot staying for the lore",
    "Currently accepting double date applications",
  ],
  tags: ["Karaoke", "Tacos"],
  badge: ["Make it", "a double"],
};

export const trouble = {
  title: ["Technical", "difficulties"],
  body: "This page isn't loading right now. Please try again later.",
  retry: "Try again",
  home: "Go to the home page",
};

export const ticker = ["Make it a double", "Connections come in pairs", "No third wheels"];

export const steps = {
  title: "How it works",
  veto: "24h veto",
  items: [
    { title: "Grab a friend.", body: "Make a duo with your best friend, roommate or gym buddy." },
    { title: "Like as a team.", body: "Either of you can like a duo. Your friend gets 24 hours to veto." },
    { title: "Meet as four.", body: "Like each other back, then plan the night in one group chat." },
  ],
};

export const promises = {
  title: ["Any pair of friends.", "No third wheels."],
  items: [
    "Any mix of genders and orientations.",
    "You only see duos where it works for all four of you.",
    "Your friend always gets a say.",
    "Not dating? Turn on group hangs.",
    "Report or block in one tap.",
  ],
};

export const mix = {
  label: "Every match gets its own color",
  name: "Coral crush",
  body: "Your duo color mixes with theirs, and that becomes your group chat color. Make more duos to unlock more colors.",
};

export const where = {
  title: "Starting close to home",
  body: "We're launching across New York, New Jersey and Pennsylvania first, so there are plenty of duos near you on day one.",
  admit: "Admit four",
  states: "NY • NJ • PA",
  start: "First nights out start February 2027",
  stub: "2+2",
  number: "No. 0001",
};

export const faq = {
  title: "Good questions",
  items: [
    {
      question: "What is a double dating app?",
      answer:
        "It's a dating app you join with a friend. On Double Dat, the two of you form a duo, match with another duo, and go on a double date as a group of four.",
    },
    {
      question: "Do we have to be a couple?",
      answer:
        "No. Double Dat is for two friends who want to meet new people together. Any mix of genders and orientations works, as long as you're both 18 or older.",
    },
    {
      question: "Can we just hang out as friends?",
      answer: "Yes. Turn on group hangs to meet other duos who are also up for a night out with no dating involved.",
    },
    {
      question: "Where and when is Double Dat launching?",
      answer: "We're starting in New York, New Jersey and Pennsylvania in February 2027, on iPhone and Android.",
    },
  ],
};

export const closing = {
  title: "See you two soon.",
  body: "Coming to iPhone and Android in February 2027. Get on the list and bring your plus one.",
};

export const footer = {
  links: [
    { label: "Instagram", href: "https://www.instagram.com/doubledatco/" },
    { label: "Privacy", href: "/privacy/" },
    { label: "Contact", href: "mailto:privacy@doubledat.co" },
  ],
  copyright: (year: number) => `© ${year} Double Dat · Connections come in pairs`,
};

export const privacy = {
  title: "Privacy notice",
  updated: "Last updated December 16, 2026",
  intro: "This notice covers the doubledat.co website. The app isn't out yet and will have its own.",
  sections: [
    {
      title: "What we collect",
      body: [
        "We use Google Analytics to see how many people visit and how they found us. It records the page you open, the site that sent you, whether you scroll to the end, links you follow to other sites, whether you use the waitlist box (not what you type in it), and your browser and device type. Your browser also sends Google your IP address, which is used to estimate your general location.",
        "The waitlist isn't open yet. If you type your email in the waitlist box, it stays in your browser: we don't receive or save it. There are no accounts here, and we never ask for your name or dating preferences. Advertising features are turned off.",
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
