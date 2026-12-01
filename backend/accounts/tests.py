from datetime import timedelta

from django.contrib.auth import get_user_model
from django.utils import timezone
from knox.models import AuthToken
from rest_framework.test import APITestCase

from .models import QuizResult


class AccountTests(APITestCase):
    def sign_up(self, email):
        response = self.client.post("/api/accounts/register",
                                    {"email": email, "password": "demo-pass-123"}, format="json")
        self.assertEqual(response.status_code, 201)
        return response.data["token"]

    def use(self, token):
        self.client.credentials(HTTP_AUTHORIZATION="Token " + token)

    def test_registration_and_independent_device_sessions(self):
        first = self.sign_up("Learner@example.test")
        credentials = {"email": "learner@example.test", "password": "demo-pass-123"}
        self.assertEqual(self.client.post("/api/accounts/register", credentials, format="json").status_code, 409)
        response = self.client.post("/api/accounts/login", credentials, format="json")
        self.assertEqual(response.status_code, 200)
        second = response.data["token"]
        self.assertNotEqual(first, second)
        self.use(first)
        url = "/api/accounts/results/sky-color"
        self.assertEqual(self.client.put(url, {"correct": False}, format="json").status_code, 204)
        self.use(second)
        self.assertEqual(self.client.get("/api/accounts/me").data["results"], {"sky-color": False})
        self.assertEqual(self.client.put(url, {"correct": True}, format="json").status_code, 204)
        self.assertEqual(QuizResult.objects.count(), 1)
        self.assertEqual(self.client.post("/api/accounts/logout").status_code, 204)
        self.assertEqual(self.client.get("/api/accounts/me").status_code, 401)
        self.use(first)
        self.assertEqual(self.client.get("/api/accounts/me").data["results"], {"sky-color": True})

    def test_account_isolation_and_expiry(self):
        first = self.sign_up("one@example.test")
        second = self.sign_up("two@example.test")
        self.use(first)
        self.client.put("/api/accounts/results/sky-color", {"correct": True}, format="json")
        self.use(second)
        self.assertEqual(self.client.get("/api/accounts/me").data["results"], {})
        AuthToken.objects.filter(user__username="two@example.test").update(expiry=timezone.now() - timedelta(seconds=1))
        self.assertEqual(self.client.put("/api/accounts/results/sky-color", {"correct": False}, format="json").status_code, 401)
        self.assertEqual(QuizResult.objects.count(), 1)

    def test_invalid_credentials_and_answers(self):
        self.assertEqual(self.client.get("/api/accounts/me").status_code, 401)
        form = {"email": "learner@example.test", "password": "short"}
        self.assertEqual(self.client.post("/api/accounts/register", form, format="json").status_code, 400)
        self.assertFalse(get_user_model().objects.exists())
        self.use(self.sign_up(form["email"]))
        self.assertEqual(self.client.post("/api/accounts/login", form, format="json").status_code, 401)
        self.assertEqual(self.client.put("/api/accounts/results/sky-color", {"correct": "false"}, format="json").status_code, 400)
        self.assertFalse(QuizResult.objects.exists())

    def test_saved_lessons_sync_and_stay_with_their_account(self):
        url = "/api/accounts/saved-lessons/sky-color"

        def bookmark(saved):
            return self.client.put(url, {"saved": saved}, format="json").status_code

        self.assertEqual(bookmark(True), 401)
        email = "bookmarks@example.test"
        first_token = self.sign_up(email)
        self.use(first_token)
        self.assertEqual(bookmark(True), 204)
        self.assertEqual(bookmark(True), 204)
        self.assertEqual(bookmark("false"), 400)
        login = self.client.post("/api/accounts/login",
                                 {"email": email, "password": "demo-pass-123"}, format="json")
        self.assertEqual(login.status_code, 200)
        self.assertEqual(login.data["savedLessons"], ["sky-color"])
        self.assertEqual(login.data["results"], {})

        self.use(self.sign_up("other-bookmarks@example.test"))
        self.assertEqual(self.client.get("/api/accounts/me").data["savedLessons"], [])
        self.assertEqual(bookmark(False), 204)
        self.use(login.data["token"])
        self.assertEqual(self.client.get("/api/accounts/me").data["savedLessons"], ["sky-color"])
        self.assertEqual(bookmark(False), 204)
        self.assertEqual(bookmark(False), 204)
        self.use(first_token)
        self.assertEqual(self.client.get("/api/accounts/me").data["savedLessons"], [])
