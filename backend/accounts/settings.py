import os
from datetime import timedelta
from pathlib import Path

from django.core.management.utils import get_random_secret_key


BASE_DIR = Path(__file__).resolve().parent.parent
DEBUG = os.environ.get("REELMIND_ENV", "local") == "local"
SECRET_KEY = (os.environ.get("DJANGO_SECRET_KEY") or get_random_secret_key()
              if DEBUG else os.environ["DJANGO_SECRET_KEY"])
ALLOWED_HOSTS = os.environ.get("DJANGO_ALLOWED_HOSTS", "localhost,127.0.0.1,[::1]").split(",")
ROOT_URLCONF = "accounts.urls"
INSTALLED_APPS = ["django.contrib.auth", "django.contrib.contenttypes", "rest_framework",
                  "corsheaders", "knox", "accounts"]
MIDDLEWARE = ["django.middleware.security.SecurityMiddleware", "corsheaders.middleware.CorsMiddleware",
              "django.middleware.common.CommonMiddleware"]
DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3",
                         "NAME": os.environ.get("REELMIND_DB_PATH", BASE_DIR / "accounts.sqlite3"),
                         "OPTIONS": {"transaction_mode": "IMMEDIATE"}}}
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"
USE_TZ = True
REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": ["knox.auth.TokenAuthentication"],
    "DEFAULT_PERMISSION_CLASSES": ["rest_framework.permissions.IsAuthenticated"],
    "DEFAULT_PARSER_CLASSES": ["rest_framework.parsers.JSONParser"],
    "DEFAULT_RENDERER_CLASSES": ["rest_framework.renderers.JSONRenderer"],
    "DEFAULT_THROTTLE_RATES": {"credentials": "20/min"},
    "NUM_PROXIES": 0,
}
REST_KNOX = {"TOKEN_TTL": timedelta(days=7)}
CORS_ALLOWED_ORIGINS = list(filter(None, os.environ.get("REELMIND_WEB_ORIGINS", "").split(",")))
CORS_ALLOWED_ORIGIN_REGEXES = [r"^http://(localhost|127\.0\.0\.1):\d+$"] if DEBUG else []
