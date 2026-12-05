# 🎈 Balloon Pop Kids – Play Store par daalne ki poori guide

Chhote bacchon (2–6 saal) ke liye game: balloons upar udte hain, baccha tap karke phodta hai, aur awaaz (Hindi/English) batati hai ki kya phoda. 5 games: **Free Pop, Colors, Numbers, ABC, Animals**. Earning **Google AdMob** ads se hoti hai (kids-safe setup ke saath).

Android Studio ki zarurat nahi – APK aur AAB **GitHub Actions** banayega.

---

## Step 1 – GitHub par daalo aur pehla APK banao (10 min)

1. GitHub par naya **private** repo banao, jaise `balloon-pop-kids`.
2. Is zip ki saari files us repo me upload karo (`.github` folder bhi – woh hidden ho sakta hai, dhyan se).
3. Repo me **Actions** tab kholo → **Build Android** chalne lagega (8–12 min).
4. Khatam hone par neeche **Artifacts** me `balloon-pop-kids-apk` download karo → phone par install karke khelo.

Is time ads **test ads** dikhenge ("Test Ad" likha hoga) – yeh sahi hai.

## Step 2 – Upload key banao (sirf ek baar)

Play Store par app daalne ke liye ek "upload key" chahiye.

1. Actions → **Create upload key (run once)** → **Run workflow** → ek password daalo (yaad rakhna / likh lena!).
2. Run khatam hone par artifact `upload-key-KEEP-SAFE` download karo. Usme 2 files hain:
   - `upload-keystore.jks` → **kahin safe rakho** (Google Drive + pen drive). Yeh kho gaya to app update karna mushkil hoga.
   - `KEYSTORE_BASE64.txt` → iska text agle step me lagega.
3. Repo → **Settings → Secrets and variables → Actions → New repository secret**, yeh 4 banao:

| Secret ka naam | Value |
|---|---|
| `KEYSTORE_BASE64` | `KEYSTORE_BASE64.txt` ka poora text |
| `STORE_PASSWORD` | aapka password |
| `KEY_PASSWORD` | wahi password |
| `KEY_ALIAS` | `upload` |

## Step 3 – AdMob account (earning ke liye)

1. https://admob.google.com par Google account se sign up karo (payment ke liye PAN/bank details baad me maangi jayengi).
2. **Apps → Add app → Android → "No, not published yet"** → naam: Balloon Pop Kids.
3. App ki settings me **"This app is directed to children"** / child-directed treatment ON karo.
4. Do **ad units** banao: **Banner** aur **Interstitial**.
5. GitHub secrets me yeh 3 aur daalo:

| Secret ka naam | Kahan milega |
|---|---|
| `ADMOB_APP_ID` | App settings me, `ca-app-pub-xxxx~yyyy` (tilde ~ wala) |
| `BANNER_ID` | Banner ad unit ID, `ca-app-pub-xxxx/zzzz` |
| `INTERSTITIAL_ID` | Interstitial ad unit ID |

6. Actions → Build Android → **Run workflow**. Ab naye build me asli ads aayenge.

⚠️ **Apne hi ads par kabhi click mat karna** aur doston se bhi mat karwana – AdMob account ban ho jata hai. Testing ke liye apne phone ko AdMob me "test device" bana lo.

## Step 4 – Google Play Console

1. https://play.google.com/console → developer account (**$25 ek baar**). Personal account ke liye naye niyam: **12 testers ke saath 14 din closed testing** karni padti hai, tab production release milti hai. Doston/family ko tester bana lo.
2. **Create app** → naam, Default language: English (India), App/Game: **Game**, Free.
3. **Store listing**: text `store/play-store-listing.md` se copy karo. Images:
   - Icon: `store/icon-512.png`
   - Feature graphic: `store/feature-graphic-1024x500.png`
   - Screenshots: APK phone par chala kar 4–6 screenshots lo.
4. **Privacy policy URL** zaroori hai: `PRIVACY_POLICY.md` me apna email daalo, phir use GitHub Pages ya Google Sites par free publish karke link daalo.
5. **App content** section (kids app ke liye sabse important):
   - Target audience: **5 and under** aur **6–8** chuno → app "Designed for Families" program me jayega.
   - Ads: **Yes, contains ads**.
   - Data safety: "No data collected by the app"; AdMob ke liye Google ka data-safety guide dekh kar bharo (device/other IDs – ads ke liye).
   - Content rating questionnaire bharo (result "Everyone/3+" aana chahiye).
6. **Testing → Closed testing → Create release** → Actions ke artifact `balloon-pop-kids-aab` se `app-release.aab` upload karo. Play App Signing "Use Google-generated key" rehne do.
7. 14 din baad **Production** me release karo.

Har naya update: code change → GitHub par push → nayi `.aab` automatically ban jayegi (version number khud badhta hai) → Play Console me upload.

## Earning ke baare me sach

- Kids apps me sirf non-personalised ads chalte hain, isliye per-1000-views kamai normal apps se kam hoti hai. Asli kamai **downloads** se aati hai.
- Downloads badhane ke liye: achhe screenshots, Hindi + English listing, WhatsApp/Instagram par parents groups me share karna, aur reviews.
- Baad me aur kamai ke tareeke: "Remove ads" in-app purchase, aur naye game modes (fruits, shapes, Hindi varnmala).

## Kya kya hai code me

| File | Kaam |
|---|---|
| `lib/game.dart` | Balloon game (udna, tap, phootna, confetti, stars) |
| `lib/home.dart` | Home screen, 5 game cards, banner ad |
| `lib/data.dart` | Rang, ginti, ABC, jaanwar – yahan naye items jodo |
| `lib/services.dart` | Awaaz (text-to-speech), sound effects, ads, save |
| `lib/parent.dart` | Parental gate + settings |
| `ci/` | Android files jo build ke time lagti hain |

Agar build fail ho jaye, Actions me laal (fail) step ka error copy karke mujhe bhejo – main fix kar dunga.
