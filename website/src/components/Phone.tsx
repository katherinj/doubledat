import { useEffect, useState } from "react";
import { phone } from "../content";
import { Cross, Envelope, Glasses, Heart } from "./Art";
import { Logo } from "./Logo";

/** A drawing of the app showing one duo. Screen readers get one sentence instead of the pieces. */
export function Phone() {
  // Picked in the browser, because the built HTML is the same for everyone. Hidden until then, so it never swaps.
  const [bio, setBio] = useState<string>();
  useEffect(() => setBio(phone.bios[Math.floor(Math.random() * phone.bios.length)]), []);

  return (
    <div className="scene" role="img" aria-label={phone.label}>
      <Glasses className="scene-glasses" />
      <div className="phone">
        <span className="phone-key phone-key-silent" />
        <span className="phone-key phone-key-up" />
        <span className="phone-key phone-key-down" />
        <span className="phone-key phone-key-power" />
        <div className="phone-screen">
          <span className="phone-island" />
          <Logo />
          <div className="phone-card">
            <div className="phone-photos">
              {phone.friends.map((friend) => (
                <div key={friend.name} className="phone-photo">
                  <span className="pill">
                    {friend.name}, {friend.age}
                  </span>
                </div>
              ))}
            </div>
            <p className="phone-name">{phone.friends.map((friend) => friend.name).join(" & ")}</p>
            <p className="phone-bio">{bio}</p>
            <div className="phone-tags">
              {phone.tags.map((tag) => (
                <span key={tag} className="pill">
                  {tag}
                </span>
              ))}
            </div>
          </div>
          <div className="phone-actions">
            <span className="round">
              <Cross />
            </span>
            <span className="round round-like">
              <Heart />
            </span>
          </div>
        </div>
      </div>
      <Envelope className="scene-envelope" />
      <div className="scene-badge">
        <span>
          {phone.badge[0]}
          <br />
          {phone.badge[1]}
        </span>
      </div>
    </div>
  );
}
