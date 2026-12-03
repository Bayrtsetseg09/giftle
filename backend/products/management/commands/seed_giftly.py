from django.core.management.base import BaseCommand

from products.models import BudgetRange, Category, Occasion, Product


class Command(BaseCommand):
    help = "Create Giftly reference data and zuvhuntuund-style sample products."

    def handle(self, *args, **options):
        category_specs = [
            ("cutecup", "CuteCup аяга"),
            ("gift-bundle", "Бэлгийн багц"),
            ("flowers", "Цэцэгс"),
            ("packaging", "Сав, баглаа боодол"),
            ("greeting", "Мэндчилгээ"),
            ("accessories", "Дагалдах зүйлс"),
            ("monita", "Монита багц"),
            ("sweets", "Амттан"),
            ("home", "Гэр ахуй"),
        ]
        categories = {
            slug: Category.objects.update_or_create(
                slug=slug, defaults={"name": name}
            )[0]
            for slug, name in category_specs
        }

        occasions = {
            slug: Occasion.objects.update_or_create(
                slug=slug, defaults={"name": name}
            )[0]
            for slug, name in [
                ("new-year", "Шинэ жил"),
                ("birthday", "Төрсөн өдөр"),
                ("romantic", "Хайртай хүнд"),
                ("mothers-day", "Ээжийн баяр"),
                ("anytime", "Бүх тохиолдол"),
            ]
        }

        budget_specs = [
            ("under-20000", "20,000₮ хүртэл", 0, 20000),
            ("20000-40000", "20,000–40,000₮", 20000, 40000),
            ("40000-60000", "40,000–60,000₮", 40000, 60000),
            ("60000-100000", "60,000–100,000₮", 60000, 100000),
            ("over-100000", "100,000₮+", 100000, None),
        ]
        budgets = {
            key: BudgetRange.objects.update_or_create(
                name=name,
                defaults={"min_price": minimum, "max_price": maximum},
            )[0]
            for key, name, minimum, maximum in budget_specs
        }

        catalog = [
            # (name, category_slug, price, occasion_slug, budget_key, is_box, is_item, is_monita, recipient, image_url, description)
            (
                "Classic улаан туузтай хайрцаг",
                "packaging",
                12000,
                "anytime",
                "under-20000",
                True,
                False,
                False,
                None,
                "https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=600",
                "Гоёмсог тууз, зөөлөн дэвсгэртэй дунд хэмжээний бэлгийн хайрцаг.",
            ),
            (
                "Premium алтлаг хүрээтэй хайрцаг",
                "packaging",
                20000,
                "birthday",
                "20000-40000",
                True,
                False,
                False,
                None,
                "https://images.unsplash.com/photo-1513885535751-8b9238bd345a?w=600",
                "Тансаг зэрэглэлийн хатуу цаасан хайрцаг, дотор чимэглэлийн хамт.",
            ),
            (
                "Сонины цаасан винтаж боодол",
                "packaging",
                15000,
                "romantic",
                "under-20000",
                True,
                False,
                False,
                "Хайртдаа",
                "https://images.unsplash.com/photo-1526047932273-341f2a7631f9?w=600",
                "Өвөрмөц винтаж сонины цаасан боодол болон торгон тууз.",
            ),
            (
                "Зүрхэн хэлбэртэй хайрцаг",
                "packaging",
                24000,
                "romantic",
                "20000-40000",
                True,
                False,
                False,
                "Хайртдаа",
                "https://images.unsplash.com/photo-1518199266791-5375a83190b7?w=600",
                "Хайртай хүндээ зориулсан зүрхэн хэлбэртэй бэлгийн хайрцаг.",
            ),
            (
                "CuteCup · Пастель мууртай аяга",
                "cutecup",
                28000,
                "birthday",
                "20000-40000",
                False,
                True,
                False,
                "Найздаа",
                "https://images.unsplash.com/photo-1514228742587-6b1558fcca3d?w=600",
                "Хөөрхөн муурны чихтэй таг, халбага дагалддаг шаазан аяга.",
            ),
            (
                "CuteCup · Зүрхэн бариултай аяга",
                "cutecup",
                32000,
                "romantic",
                "20000-40000",
                False,
                True,
                False,
                "Хайртдаа",
                "https://images.unsplash.com/photo-1577937927133-66ef06acdf18?w=600",
                "Өглөө бүр хайрыг сануулах зүрхэн бариултай өхөөрдөм аяга.",
            ),
            (
                "Улаан сарнайн цоморлог баглаа",
                "flowers",
                45000,
                "romantic",
                "40000-60000",
                False,
                True,
                False,
                "Хайртдаа",
                "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600",
                "Сонины цаасанд өвөрмөцөөр боосон шинэ улаан сарнайн баглаа.",
            ),
            (
                "Ээждээ зориулсан тюльпан баглаа",
                "flowers",
                52000,
                "mothers-day",
                "40000-60000",
                False,
                True,
                False,
                "Ээждээ",
                "https://images.unsplash.com/photo-1520763185298-1b434c919102?w=600",
                "Зөөлөн ягаан болон цагаан тюльпан цэцгийн тансаг баглаа.",
            ),
            (
                "Гар хийцийн анхилуун лаа",
                "home",
                18000,
                "romantic",
                "under-20000",
                False,
                True,
                False,
                "Ээждээ",
                "https://images.unsplash.com/photo-1602874801007-bd458bb1b8b6?w=600",
                "Байгалийн шар буурцгийн лав, ваниль болон сарнайн үнэртэй лаа.",
            ),
            (
                "Бельги шоколадны цуглуулга",
                "sweets",
                19500,
                "anytime",
                "under-20000",
                False,
                True,
                False,
                "Найздаа",
                "https://images.unsplash.com/photo-1549007994-cb92caebd54b?w=600",
                "Бэлгийн багц бүрт төгс зохицох гар хийцийн шоколадны хайрцаг.",
            ),
            (
                "Чихмэл бамбарууш мини",
                "accessories",
                22000,
                "birthday",
                "20000-40000",
                False,
                True,
                False,
                "Дүүдээ",
                "https://images.unsplash.com/photo-1559454403-b8fb88521f11?w=600",
                "Зөөлөн хөвсгөр мини бамбарууш, бэлгийн хайрцаг дотор багтана.",
            ),
            (
                "Тэмдэглэлийн дэвтэр & үзэг",
                "accessories",
                16000,
                "anytime",
                "under-20000",
                False,
                True,
                False,
                "Багшдаа",
                "https://images.unsplash.com/photo-1531346878377-a5be20888e57?w=600",
                "Хатуу хавтастай өдөр тутмын тэмдэглэлийн дэвтэр.",
            ),
            (
                "Алтан хүрээтэй мэндчилгээний карт",
                "greeting",
                6500,
                "anytime",
                "under-20000",
                False,
                True,
                False,
                None,
                "https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?w=600",
                "Таны сэтгэлийн үгийг бичих дугтуйтай тансаг мэндчилгээ.",
            ),
            (
                "Open When · 10 захидлын иж бүрдэл",
                "greeting",
                19000,
                "romantic",
                "under-20000",
                False,
                True,
                False,
                "Хайртдаа",
                "https://images.unsplash.com/photo-1586075010923-2dd4570fb338?w=600",
                "Янз бүрийн сэтгэл хөдөлгөм мөчид нээх 10 ширхэг дугтуй, карт.",
            ),
            # Ready-made bundles & Monita sets
            (
                "Монита багц #1 - Санта Өвөөгийн Шуудан",
                "monita",
                23000,
                "new-year",
                "20000-40000",
                False,
                False,
                True,
                "Найздаа",
                "https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=600",
                "Шинэ жилийн монитад хамгийн их сонгогддог бэлэн багц.",
            ),
            (
                "Монита багц #2 - Өвлийн Дулаахан",
                "monita",
                28000,
                "new-year",
                "20000-40000",
                False,
                False,
                True,
                "Өөртөө",
                "https://images.unsplash.com/photo-1512820790803-83ca734da794?w=600",
                "Халуун шоколад, оймс болон мини лаатай өвлийн бэлэн багц.",
            ),
            (
                "Dino хос аягатай бэлгийн багц",
                "gift-bundle",
                93000,
                "romantic",
                "60000-100000",
                False,
                False,
                True,
                "Хайртдаа",
                "https://images.unsplash.com/photo-1607344645866-009c320b63e0?w=600",
                "Хосуудад зориулсан CuteCup хос аяга, шоколад, мэндчилгээний багц.",
            ),
            (
                "Cat Paw бэлэн бэлгийн багц",
                "gift-bundle",
                87000,
                "birthday",
                "60000-100000",
                False,
                False,
                True,
                "Найздаа",
                "https://images.unsplash.com/photo-1513885535751-8b9238bd345a?w=600",
                "Мууран аяга, анхилуун лаа болон чихмэл тоглоомтой бэлэн хайрцаг.",
            ),
            (
                "Ээждээ Хайрын Бэлэн Багц",
                "gift-bundle",
                115000,
                "mothers-day",
                "over-100000",
                False,
                False,
                False,
                "Ээждээ",
                "https://images.unsplash.com/photo-1520763185298-1b434c919102?w=600",
                "Цэцгийн баглаа, анхилуун лаа, торгон ороолт, мэндчилгээний хамт.",
            ),
            (
                "Аавдаа Хүндэтгэлийн Багц",
                "gift-bundle",
                89000,
                "birthday",
                "60000-100000",
                False,
                False,
                False,
                "Аавдаа",
                "https://images.unsplash.com/photo-1531346878377-a5be20888e57?w=600",
                "Арьсан тэмдэглэлийн дэвтэр, кофе аяга, мэндчилгээний багц.",
            ),
        ]

        for (
            name,
            category_slug,
            price,
            occasion_slug,
            budget_key,
            is_box,
            is_item,
            is_monita,
            recipient,
            image_url,
            description,
        ) in catalog:
            Product.objects.update_or_create(
                name=name,
                defaults={
                    "category": categories[category_slug],
                    "occasion": occasions[occasion_slug],
                    "budget_range": budgets[budget_key],
                    "price": price,
                    "description": description,
                    "image_url": image_url,
                    "recipient": recipient,
                    "is_box": is_box,
                    "is_gift_item": is_item,
                    "is_monita": is_monita,
                },
            )

        legacy_images = {
            "Classic бэлгийн хайрцаг": "https://images.unsplash.com/photo-1549465220-1a8b9238cd48?w=600",
            "Premium бэлгийн хайрцаг": "https://images.unsplash.com/photo-1513885535751-8b9238bd345a?w=600",
            "Гар хийцийн лаа": "https://images.unsplash.com/photo-1602874801007-bd458bb1b8b6?w=600",
            "Шоколадны багц": "https://images.unsplash.com/photo-1549007994-cb92caebd54b?w=600",
            "Тэмдэглэлийн дэвтэр": "https://images.unsplash.com/photo-1531346878377-a5be20888e57?w=600",
            "Цэцгийн баглаа": "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600",
            "Dino хос аягатай багц": "https://images.unsplash.com/photo-1607344645866-009c320b63e0?w=600",
        }
        for legacy_name, legacy_url in legacy_images.items():
            Product.objects.filter(name=legacy_name, image_url="").update(image_url=legacy_url)

        self.stdout.write(
            self.style.SUCCESS(
                f"Giftly seed complete: {Category.objects.count()} categories, "
                f"{Occasion.objects.count()} occasions, {BudgetRange.objects.count()} budgets, "
                f"{Product.objects.count()} products."
            )
        )
