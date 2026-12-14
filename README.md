# Vatandosh — mobil ilova

Xorijdagi o'zbek mutaxassislari uchun LinkedIn kabi professional tarmoq.
«Vatandoshlar» jamoat fondi uchun. Hozircha faqat Android, keyin iOS
(kod Flutter'da, shuning uchun iOS versiyasi shu kod bazasidan chiqadi).

## Ekranlar (0.1 versiya)

- **Kirish** — OneID, telefon raqam, Google, Apple (hozircha namunaviy, backend ulanmagan)
- **Lenta** — fond e'lonlari va a'zolar yangiliklari
- **Qidiruv** — mutaxassislarni soha, ko'nikma, ism bo'yicha qidirish, "Mentorlikka tayyor" filtri
- **Imkoniyatlar** — ish o'rinlari, mentorlik, loyihalar
- **Profil** — ish tajribasi, ta'lim, ko'nikmalar, "Vatanga hissa" belgilari

Barcha ma'lumotlar hozircha `lib/data/mock_data.dart` faylida — namunaviy.

## CI/CD: APK va AAB

Har `main` ga push'da GitHub Actions avtomatik ravishda:

1. Kodni tahlil qiladi (`flutter analyze`) va testlarni ishga tushiradi
2. **APK** yig'adi — telefonga to'g'ridan-to'g'ri o'rnatish uchun
3. **AAB** yig'adi — Google Play'ga yuklash uchun

Fayllar: **Actions → oxirgi ishga tushirish → Artifacts** bo'limida.

`v` bilan boshlanadigan teg qo'yilsa (masalan `v0.1.0`), fayllar
**Releases** sahifasiga ham chiqadi:

```bash
git tag v0.1.0 && git push origin v0.1.0
```

## Mahalliy ishga tushirish

```bash
flutter create --platforms=android --org uz.vatandoshlar --project-name vatandosh .
flutter pub get
flutter run
```

## Keyingi qadamlar

- [ ] Ma'lumotlar bazasi va avtorizatsiyani ulash
- [ ] `android/` papkasini repozitoriyga qo'shish va Google Play upload kalitini GitHub Secrets orqali ulash
- [ ] Xabarlar bo'limi
- [ ] Profilni tahrirlash
- [ ] iOS versiyasi
