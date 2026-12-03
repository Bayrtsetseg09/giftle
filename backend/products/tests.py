from django.test import TestCase
from rest_framework.test import APIClient

from products.models import BudgetRange, Category, Occasion, Product


class ProductApiTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.cat = Category.objects.create(name="CuteCup аяга", slug="cutecup")
        self.box_cat = Category.objects.create(name="Сав, баглаа боодол", slug="packaging")
        self.occasion = Occasion.objects.create(name="Хайртай хүнд", slug="romantic")
        self.budget = BudgetRange.objects.create(name="20,000–40,000₮", min_price=20000, max_price=40000)
        Product.objects.create(
            category=self.cat,
            occasion=self.occasion,
            budget_range=self.budget,
            name="Зүрхэн аяга",
            description="Хөөрхөн аяга",
            price=28000,
            recipient="Хайртдаа",
            is_box=False,
            is_gift_item=True,
        )
        Product.objects.create(
            category=self.box_cat,
            name="Classic хайрцаг",
            price=12000,
            is_box=True,
            is_gift_item=False,
        )

    def test_categories_include_product_count(self):
        res = self.client.get("/api/categories/")
        self.assertEqual(res.status_code, 200)
        counts = {row["slug"]: row["product_count"] for row in res.json()}
        self.assertEqual(counts["cutecup"], 1)
        self.assertEqual(counts["packaging"], 1)

    def test_products_filter_by_category_slug_and_type(self):
        res = self.client.get("/api/products/", {"category": "cutecup"})
        self.assertEqual(res.status_code, 200)
        self.assertEqual(len(res.json()), 1)
        self.assertEqual(res.json()[0]["name"], "Зүрхэн аяга")

        boxes = self.client.get("/api/products/", {"type": "box"})
        self.assertEqual(boxes.status_code, 200)
        self.assertEqual(len(boxes.json()), 1)
        self.assertEqual(boxes.json()[0]["name"], "Classic хайрцаг")
