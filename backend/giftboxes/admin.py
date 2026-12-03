from django.contrib import admin
from .models import CustomGiftBox

@admin.register(CustomGiftBox)
class CustomGiftBoxAdmin(admin.ModelAdmin):
    list_display = ("id", "recipient", "budget", "total_price", "created_at")
    list_filter = ("recipient", "budget")
    search_fields = ("recipient", "greeting_message")
