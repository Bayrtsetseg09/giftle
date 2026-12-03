from django.db import models
from django.conf import settings
from products.models import Product


class CustomGiftBox(models.Model):
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="giftly_custom_boxes",
    )
    recipient = models.CharField(max_length=50, blank=True)
    budget = models.CharField(max_length=50, blank=True)
    box = models.ForeignKey(
        Product,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="giftbox_boxes",
    )
    items = models.ManyToManyField(Product, blank=True, related_name="giftbox_items")
    greeting_message = models.TextField(blank=True)
    open_when_notes = models.JSONField(default=list, blank=True)
    total_price = models.PositiveIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if self.pk:
            box_price = self.box.price if self.box else 0
            items_price = sum(item.price for item in self.items.all())
            computed = box_price + items_price
            if self.total_price != computed:
                self.total_price = computed
                super().save(update_fields=["total_price"])

    def __str__(self):
        return f"GiftBox #{self.id} - {self.total_price}₮"
