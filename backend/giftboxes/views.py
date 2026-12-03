from rest_framework import generics, permissions
from .models import CustomGiftBox
from .serializers import CustomGiftBoxSerializer


class CustomGiftBoxCreateView(generics.ListCreateAPIView):
    serializer_class = CustomGiftBoxSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return CustomGiftBox.objects.filter(user=self.request.user).prefetch_related("items").select_related("box").order_by("-created_at")

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
