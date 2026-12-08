# Pelito

> *Find your little joy.*

**Pelito**, kozmetik, parfüm ve cilt bakımı ürünlerinin listelendiği, Flutter ile geliştirilmiş bir mobil katalog ve alışveriş uygulamasıdır. Ürün verileri [DummyJSON API](https://dummyjson.com/) üzerinden asenkron olarak çekilir; sepet, favoriler ve kullanıcı bilgileri cihazda yerel olarak saklanır.

---

# Ekranlar ve Özellikler

* **Splash & Login:** Animasyonlu açılış ekranı ve yerel kullanıcı girişi.
* **Ana Sayfa (Home):** Kategori filtreleme (*All, Beauty, Fragrances, Skin Care*), ürün arama, öne çıkanlar alanı ve 2 sütunlu ürün listesi.
* **Ürün Detayı:** Ürün görselleri, marka/kategori etiketi, puanlama, ürün açıklaması, teknik özellikler ve favorilere/sepete ekleme.
* **Favoriler:** Beğenilen ürünlerin listelenmesi ve favorilerden çıkarılması.
* **Sepet (Cart):** Ürün adedi artırma/azaltma, ürün silme ve toplam tutar hesabı.
* **Ödeme & Sipariş Onayı (Checkout):** Teslimat adresi düzenleme, ödeme yöntemi seçimi ve sipariş tamamlama ekranı.

---

# Kullanılan Teknolojiler

* **Flutter SDK:** 3.41.6
* **Dart SDK:** 3.11.4
* **API & Veri Yönetimi:** `http` (DummyJSON REST API), `shared_preferences` (yerel veri saklama)
* **Mimari:** Model – Service – Screen katmanlı klasör yapısı (`models/`, `services/`, `screens/`, `widgets/`, `theme/`)

---


# Ekran Görüntüleri

| Splash | Login | Home |
|:---:|:---:|:---:|
| ![Splash](screenshots/01_splash.png) | ![Login](screenshots/02_login.png) | ![Home](screenshots/03_home.png) |

| Product Detail | Favorites (Liste) | Favorites (Boş) |
|:---:|:---:|:---:|
| ![Product Detail](screenshots/04_product_detail.png) | ![Favorites](screenshots/05_favorites.png) | ![Favorites Empty](screenshots/05_favorites2.png) |

| Cart (Dolu) | Cart (Boş) | Checkout |
|:---:|:---:|:---:|
| ![Cart](screenshots/06_cart.png) | ![Cart Empty](screenshots/06_cart2.png) | ![Checkout](screenshots/07_checkout.png) |

| Checkout (Adres Düzenleme) | Order Confirmed |
|:---:|:---:|
| ![Checkout Edit](screenshots/07_checkout2.png) | ![Order Confirmed](screenshots/08_order_confirmed.png) |
---

# Kurulum ve Çalıştırma

```bash
# 1. Depoyu klonlayın
git clone https://github.com/zynpozdmr/pelito.git
cd pelito

# 2. Paketleri yükleyin
flutter pub get

# 3. Uygulamayı çalıştırın
flutter run