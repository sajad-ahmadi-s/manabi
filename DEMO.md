# Manabi offline classroom walkthrough

Use an installed app or open the web build from a local server. The classroom uses bundled files and device storage. No credentials or backend are needed. On the web, use the same browser profile and origin throughout. To serve the web build without an external CDN, run the following from the Flutter repository.

```sh
flutter build web --no-web-resources-cdn
python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Open [the local app](http://127.0.0.1:8080). Keep the local server running, including during refresh.

## 1. Enter and prepare

- [ ] Choose **Try offline demo** (ورود به دموی آفلاین) on the sign-in screen, under Account, or on the offline startup screen. A fresh ordinary installation starts in Persian. With no language preference the demo starts in English. Settings apply across both modes.
- [ ] You are Rowan, the organizer. For a repeat run, choose **Reset demo** and confirm. This discards previous classroom work.
- [ ] Choose **New exam**, enter a title, question count and duration, then **Save draft**. Go back. Select **Edit draft** on the supplied Number trails draft, change its title and save. The supplied draft already has a booklet and key.
- [ ] On the published Number trails and Six tiles cards choose **Preview exam**, then **Open booklet**. Close the booklet and finish the preview. Preview answers are discarded. Leave both published samples available for the next steps.

## 2. Take the exams as Mina

- [ ] Choose **Switch to student**, then **Enter exam code**. Try UNKNOWN and expect an unavailable message. Replace it with **QUIZ3** and choose **Start exam**.
- [ ] Open the booklet. Select B on question 1. After it saves, restart the app or refresh the browser. Re-enter QUIZ3 before the 30-minute timer expires. Check the saved answer and remaining time. Select C on question 2 and A on question 3. Submit and confirm. The result should be pending.
- [ ] Return to the dashboard and enter **TILES6**. Read the booklet, then use **Add sample drawing** or upload a small image of a rectangle divided into six squares. Restart and re-enter TILES6 to verify the page remains. Submit, confirm and go back.

## 3. Mark, release and look up results

- [ ] Switch to the organizer. In Six tiles, open **Descriptive marking**. Select Kai, inspect the staged page, enter 19 and save. Select Mina, inspect her page, enter 18 and save. Mark every submission before releasing.
- [ ] For each exam open **Results** and choose **Finalize and release**. Return to the dashboard between exams.
- [ ] Switch to the student. Open **Results** on each submitted exam. Expect 3/3 on Number trails and 18/20 with rank 2 on Six tiles. The separate Number trails review starts released with 2/3.
- [ ] Reset twice. Each time expect the original four organizer cards, one staged written submission and the released review. **Exit demo** returns to ordinary startup and keeps the classroom for later.

## Simulation limits

The accounts, plan, schedules, codes and classmates are local simulations. The two sample codes work independently of the displayed schedule. Objective attempts have a real local timer. Use reset after expiry. The written flow uses local pages and manual marks. Marking feedback stays in the organizer view. The examples are in English. Interface language, theme and color settings are shared and survive reset. The existing Jalali calendar remains available.

Use one tab and fictional data. Browser storage limits apply. Clearing app or site data removes the classroom and may also remove ordinary data. Use **Reset demo** for the classroom alone. This walkthrough covers the supplied scoring keys and local ranking. Server authentication, server scheduling, billing, concurrent submissions and synchronization require separate connected testing.
