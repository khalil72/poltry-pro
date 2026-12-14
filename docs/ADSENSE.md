# Preparing PoultryPro for Google AdSense

PoultryPro is built so that you can apply to AdSense once the site is live on its own domain. Nothing here guarantees approval. Google decides, and it reviews the live site, its content and its traffic.

No publisher ID, ads.txt entry or ad code is included. Until you enter your own real publisher ID, no Google ad script loads and `/ads.txt` returns "not found".

## What the site already does

- **Ads only on the guides.** Ad units can appear on the guides list, guide category pages, and inside and at the end of guide articles. They never appear on the landing page, forms, legal pages or anywhere in the farm software.
- **Clearly labelled.** Each unit is marked "Advertisement" and sits apart from links and buttons, so it cannot be mistaken for navigation or content.
- **Off by default.** Ads need all three: the **Advertising** feature on (Administration > Platform), **Show Google AdSense ads on the guides** on (Website content > Advertising), and a valid publisher ID. The admin refuses to switch ads on without an ID in the form `ca-pub-` followed by 16 digits.
- **Preview for editors.** While you are signed in with access to website content and ads are not live, empty "Ad space" boxes show where units will go. Visitors never see them.
- **ads.txt.** Once a real publisher ID is saved, `/ads.txt` serves Google's line for it. **Extra ads.txt lines** is only for lines another ad network has given you.
- **Policies in place.** Privacy policy, cookie policy, terms, disclaimer and editorial policy pages are linked from every footer. The cookie policy describes Google's advertising cookies.
- **Consent.** The footer has a **Cookie settings** link. When ads are live it opens Google's consent message. Visitors in the UK, EEA and Switzerland must be asked for consent before personalised ads, through a Google-certified consent message (see step 4 below).
- **Original, useful content.** 25 guides on poultry farming, each listing its sources, with an editorial policy explaining how they are written and corrected. Each guide states that it was drafted with AI writing tools.
- **Technical basics.** Fast pages, mobile layouts, a sitemap at `/sitemap.xml`, `robots.txt`, canonical links, structured data and no broken links in our checks.

## Before you apply

1. **Go live on your own domain with HTTPS.** AdSense reviews the real site, not localhost.
2. **Fill in real details only.** Company name, public contact email, and `COMPANY_LEGAL_NAME` and `COMPANY_ADDRESS` in `.env`, used in the privacy policy. Do not leave placeholders.
3. **Have the guides reviewed.** They were drafted with AI tools. Ask someone with poultry or veterinary expertise to check them, correct anything wrong, and add your own experience where you can. Original, accurate and useful content matters most in the review.
4. **Have the legal pages reviewed** for the countries you operate in.
5. **Verify the site in Google Search Console** (Website content > SEO) and submit the sitemap. Let Google index the guides before applying.
6. **Do not buy traffic, use traffic exchanges, or click your own ads**, and do not ask anyone else to. This breaks AdSense policy and can close your account.

## Applying and switching ads on

1. Sign up at https://adsense.google.com with the site's domain.
2. Google gives you a publisher ID (`ca-pub-` and 16 digits). Enter it in **Website content > Advertising > AdSense publisher ID**, switch on **Show Google AdSense ads on the guides**, and save. Make sure **Advertising** is on in Administration > Platform. `/ads.txt` now serves Google's line. While the ad unit IDs are empty no ad units are shown: the guide pages only carry Google's AdSense script, which is the code AdSense looks for to verify the site.
3. In AdSense, run the site verification and the ads.txt check. Then request review.
4. In AdSense, go to **Privacy & messaging** and set up the European regulations (GDPR) message for the site, using Google's own consent message. Without it, visitors in the UK, EEA and Switzerland would not be asked for consent as the cookie policy says.
5. After approval, create three display ad units in AdSense and enter their numeric IDs in **Ad unit ID: inside guides**, **end of guides** and **guide lists**.
6. Open a guide in a private browser window and check that the units appear and are labelled.

If you turn on Auto ads in AdSense, Google can only place them on the guide pages, because the AdSense script is not loaded anywhere else.

## To stop ads

Switch off **Show Google AdSense ads on the guides**, or the **Advertising** feature. The ad script and units stop loading at once. `/ads.txt` keeps serving while the publisher ID is saved. Clear the ID to remove it.
