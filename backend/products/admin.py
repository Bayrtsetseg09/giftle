from django.contrib import admin
from .models import BudgetRange, Category, Occasion, Product

admin.site.register(Category)
admin.site.register(Occasion)
admin.site.register(BudgetRange)


@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    list_display = ("name", "category", "price", "is_box", "is_gift_item", "stock")
    list_filter = ("category", "occasion", "budget_range", "is_box", "is_gift_item")
    search_fields = ("name", "description", "recipient")
