# Raman | ڕامان

کاتەکانی بانگ و زیکر

A Flutter app for bang (prayer) times, zhikr and tasbih, with a Kurdish
interface and Arabic zhikr text.

- Prayer times for 8 cities, with a live countdown to the next bang
- Tick off today's prayers and see the last seven days
- The words of the bang, and the dua after it
- Zhikrs for 11 moments of the day (morning, evening, after prayer, sleep, home,
  mosque and more), each with its source and a tasbih counter
- Dark mode
- Today's times stay available without internet after the first download

## Run

    flutter pub get
    flutter run

## Good to know

- Times come from the [Aladhan API](https://aladhan.com/prayer-times-api)
  (Muslim World League method). They can differ from your local mosque.
- The app expects the phone to be set to Iraq time.
- Check the Arabic text against a trusted source such as Hisn al-Muslim.

Built with Claude (AI). Fonts: Vazirmatn and Noto Naskh Arabic, under the SIL
Open Font License (see `assets/fonts`).
