# Giftly — Зөвхөн түүнд

Flutter + Django REST Framework + SQLite дээр ажиллах бэлгийн дэлгүүрийн төсөл.

## 1. Django backend асаах (Windows PowerShell)

```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python manage.py migrate
python manage.py seed_giftly
python manage.py runserver 0.0.0.0:8000
```

Django admin хэрэглэгч үүсгэх:

```powershell
python manage.py createsuperuser
```

Admin: http://127.0.0.1:8000/admin/

## 2. Flutter асаах

Шинэ terminal нээгээд:

```powershell
cd frontend
flutter pub get
flutter run -d chrome
```

Android emulator ашиглах бол:

```powershell
flutter run
```

API хаяг:
- Chrome / desktop: `http://127.0.0.1:8000/api`
- Android emulator: `http://10.0.2.2:8000/api`

Бодит Android утсаар туршихдаа `frontend/lib/services/api_service.dart` доторх `baseUrl`-ийг компьютерийнхээ LAN IPv4 хаягтай солино (жишээ нь `http://192.168.1.10:8000/api`) мөн утас, компьютер нэг Wi-Fi-д холбогдсон байна.

## 3. Demo бүтээгдэхүүн нэмэх

`seed_giftly` команд нь жишээ ангилал, тохиолдол, үнийн ангилал болон бүтээгдэхүүнүүдийг үүсгэнэ:

```powershell
python manage.py seed_giftly
```

Бүтээгдэхүүний зурагны URL-ийг Django admin хэсгээс бүтээгдэхүүн бүрийн `image_url` талбарт оруулна. Зураггүй үед Flutter placeholder дүрс харуулна.

## 4. Аппын боломжууд

- Нүүр хуудас: API-аас бүтээгдэхүүн татаж харуулах
- Бэлгийн дэлгүүр: нэр, ангилал, хүлээн авагч, үнийн шүүлтүүр
- Бэлэг угсрах: хайрцаг, бүтээгдэхүүн, зурвас сонгох
- Сагс ба захиалга: утас, хүргэлтийн хаягтай захиалга үүсгэх
- Захиалгын түүх: захиалга болон угсарсан бэлгийн бүртгэл
- Миний булан: бүртгэл, нэвтрэх, гарах
- Монгол хэл, бүдэг ягаан + цагаан өнгийн загвар

## Анхаарах зүйл

Энэ нь локал хөгжүүлэлтэд зориулсан хувилбар. Нийтэд байрлуулахын өмнө Django `SECRET_KEY`, `DEBUG`, `ALLOWED_HOSTS`, HTTPS, зөвшөөрөл болон захиалгын эзэмшлийн шалгалтыг production түвшинд тохируулна.
