import type { NoticeText } from "./components/Notice";

// Terms and Cookies. Drafts written from what the app and site do: have a lawyer review them before launch.
// Update the text and its date whenever that changes. The privacy notice is in content.ts.

const updated = "Last updated December 27, 2026";
const email = "privacy@doubledat.co";

export const terms: NoticeText = {
  title: "Terms",
  updated,
  intro:
    "These terms cover the Double Dat app and the doubledat.co website. By creating an account or using either one, you agree to them. If you don't agree, please don't use Double Dat.",
  sections: [
    {
      title: "Who can use Double Dat",
      body: [
        "You must be 18 or older. Use your own account, give your real age, and keep the email address you sign in with secure, because anyone who can read that inbox can sign in as you.",
        "You can't use Double Dat if we've suspended you, or if the law where you live doesn't allow it.",
      ],
    },
    {
      title: "How duos work",
      body: [
        "You and a friend make a duo and meet other duos together. Either of you can like another duo for you both, and the other has 24 hours to veto it. When two duos like each other, all four people share a group chat.",
        "Only invite a friend who wants to join. Either of you can leave a duo at any time.",
      ],
    },
    {
      title: "How to treat people",
      body: [
        "Don't harass, threaten, hate on, impersonate or scam anyone. Don't post sexual, violent or illegal content, ask people for money, advertise, or share someone's private details or photos without their OK.",
        "Don't use bots, copy other people's profiles or data, get around a block or suspension, or try to break or overload the service.",
      ],
    },
    {
      title: "What you post",
      body: [
        "Your photos, profile and messages stay yours. You let us store them, resize them, check them and show them to other people as far as we need to run Double Dat. Only post what you have the right to share.",
        "We may review, hide or remove content that breaks these terms.",
      ],
    },
    {
      title: "Staying safe",
      body: [
        "We don't run criminal background checks, and we can't promise that people are who they say they are. Meet in public, tell someone where you'll be, and use your own judgment. You're responsible for what you do on and after a date.",
        "You can report or block people in the app. If you're in danger, call your local emergency number first.",
      ],
    },
    {
      title: "Ending your account",
      body: [
        "You can delete your account in the app at any time, from Me. We can hide or suspend an account that breaks these terms or puts people at risk.",
      ],
    },
    {
      title: "What we can't promise",
      body: [
        "We work to keep Double Dat running well, but we provide it as it is. We can't promise that it will always be available or free of mistakes, or that you'll find a match.",
        "As far as the law allows, we aren't responsible for what other people do, or for indirect losses from using Double Dat. Nothing here takes away rights the law gives you.",
      ],
    },
    {
      title: "Changes to these terms",
      body: [
        "We may update these terms as Double Dat changes. We'll change the date at the top, and tell you in the app or by email before a big change takes effect.",
      ],
    },
  ],
  contact: { title: "Questions", body: "Email us about these terms:", email },
};

export const cookies: NoticeText = {
  title: "Cookies policy",
  updated,
  intro:
    "Cookies are small files a website saves in your browser. This page covers the cookies on doubledat.co and what the Double Dat app saves on your phone.",
  sections: [
    {
      title: "Cookies on the website",
      body: [
        "Google Analytics sets two cookies, _ga and one starting with _ga_. They tell visits apart, so we can see how many people visit and how they found us. They last up to two years.",
        "We don't use advertising cookies, and Google's advertising features are turned off.",
        "The terms, privacy and cookies pages, and the pages our emails link to, don't load Google Analytics.",
      ],
    },
    {
      title: "The waitlist check",
      body: [
        "When the waitlist is open, its form uses Cloudflare Turnstile to check that signups come from people, not bots. Turnstile looks at your browser to do that, and may save information in it.",
      ],
    },
    {
      title: "What the app saves",
      body: [
        "The app doesn't use browser cookies. It keeps you signed in with a key saved in your phone's secure storage.",
        "The app may count actions, like making a duo or sending a message, under a random ID for that install. Those counts never include your name, email address, messages, location or who you date.",
      ],
    },
    {
      title: "Your choices",
      body: [
        "Block or delete cookies for doubledat.co in your browser settings, or install Google's opt-out add-on. The site works the same either way.",
        "Signing out removes the app's sign-in key from your phone.",
      ],
    },
  ],
  contact: { title: "Questions", body: "Email us about cookies or your data:", email },
  linksTitle: "Read more",
  links: [
    { label: "Our privacy notice", href: "/privacy/" },
    { label: "Google Analytics opt-out add-on", href: "https://tools.google.com/dlpage/gaoptout" },
  ],
};
