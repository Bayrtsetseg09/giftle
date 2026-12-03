from django.db import models
from django.conf import settings
from products.models import Product
from giftboxes.models import CustomGiftBox


class Order(models.Model):
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="giftly_orders",
    )
    STATUS_CHOICES = [
        ("pending", "Хүлээгдэж буй"),
        ("paid", "Төлөгдсөн"),
        ("delivering", "Хүргэлтэд гарсан"),
        ("completed", "Хүргэгдсэн"),
    ]

    phone = models.CharField(max_length=30)
    address = models.TextField()
    total_amount = models.PositiveIntegerField(default=0)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default="pending")
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Order #{self.id} ({self.phone})"


class OrderItem(models.Model):
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="items")
    product = models.ForeignKey(
        Product, on_delete=models.SET_NULL, null=True, blank=True
    )
    gift_box = models.ForeignKey(
        CustomGiftBox, on_delete=models.SET_NULL, null=True, blank=True
    )
    title = models.CharField(max_length=200)
    unit_price = models.PositiveIntegerField()
    quantity = models.PositiveIntegerField(default=1)

    def __str__(self):
        return f"{self.title} x{self.quantity}"
