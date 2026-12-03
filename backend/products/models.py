from django.db import models


class Category(models.Model):
    name = models.CharField(max_length=120)
    slug = models.SlugField(unique=True, blank=True, null=True)

    def __str__(self):
        return self.name


class Occasion(models.Model):
    """Lookup table for the event a gift is intended for."""
    name = models.CharField(max_length=100, unique=True)
    slug = models.SlugField(max_length=120, unique=True)

    def __str__(self):
        return self.name


class BudgetRange(models.Model):
    """Lookup table used to filter products by a named price range."""
    name = models.CharField(max_length=100, unique=True)
    min_price = models.PositiveIntegerField(default=0)
    max_price = models.PositiveIntegerField(null=True, blank=True)

    def __str__(self):
        return self.name


class Product(models.Model):
    RECIPIENT_CHOICES = [
        ("Ээждээ", "Ээждээ"),
        ("Хайртдаа", "Хайртдаа"),
        ("Найздаа", "Найздаа"),
        ("Өөртөө", "Өөртөө"),
        ("Дүүдээ", "Дүүдээ"),
        ("Аавдаа", "Аавдаа"),
        ("Эмээдээ", "Эмээдээ"),
        ("Өвөөдөө", "Өвөөдөө"),
        ("Багшдаа", "Багшдаа"),
    ]

    category = models.ForeignKey(
        Category, on_delete=models.CASCADE, related_name="products"
    )
    occasion = models.ForeignKey(
        Occasion, on_delete=models.SET_NULL, null=True, blank=True, related_name="products"
    )
    budget_range = models.ForeignKey(
        BudgetRange, on_delete=models.SET_NULL, null=True, blank=True, related_name="products"
    )
    name = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    price = models.PositiveIntegerField()
    image_url = models.URLField(blank=True)
    recipient = models.CharField(
        max_length=50, choices=RECIPIENT_CHOICES, blank=True, null=True
    )
    is_monita = models.BooleanField(default=False)
    is_box = models.BooleanField(default=False)
    is_gift_item = models.BooleanField(default=True)
    stock = models.PositiveIntegerField(default=10)

    def __str__(self):
        return self.name
