from django.urls import path
from knox.views import LogoutView

from . import views

urlpatterns = [
    path("api/accounts/register", views.Register.as_view()),
    path("api/accounts/login", views.SignIn.as_view()),
    path("api/accounts/me", views.current_account),
    path("api/accounts/logout", LogoutView.as_view()),
    path("api/accounts/results/<slug:lesson>", views.save_result),
    path("api/accounts/saved-lessons/<slug:lesson>", views.set_lesson_saved),
]
