from django.contrib.auth import authenticate, get_user_model
from django.db import IntegrityError, transaction
from knox.models import AuthToken
from rest_framework import serializers, status
from rest_framework.decorators import api_view
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView

from .models import QuizResult, SavedLesson


class Credentials(serializers.Serializer):
    email = serializers.EmailField(max_length=150)
    password = serializers.CharField(max_length=128, trim_whitespace=False, write_only=True)


def account_data(user):
    results = QuizResult.objects.filter(learner=user).values_list("lesson", "correct")
    saved = SavedLesson.objects.filter(learner=user).values_list("lesson", flat=True)
    return {"email": user.email, "results": dict(results), "savedLessons": list(saved)}


def session_response(user, response_status):
    _, token = AuthToken.objects.create(user=user)
    return Response({**account_data(user), "token": token}, status=response_status,
                    headers={"Cache-Control": "no-store"})


class CredentialView(APIView):
    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "credentials"


class SignIn(CredentialView):
    def post(self, request):
        form = Credentials(data=request.data)
        form.is_valid(raise_exception=True)
        data = form.validated_data
        user = authenticate(request, username=data["email"].lower(), password=data["password"])
        if user is None:
            return Response(status=status.HTTP_401_UNAUTHORIZED)
        return session_response(user, status.HTTP_200_OK)


class Register(CredentialView):
    def post(self, request):
        form = Credentials(data=request.data)
        form.is_valid(raise_exception=True)
        email = form.validated_data["email"].lower()
        password = form.validated_data["password"]
        if len(password) < 8:
            return Response(status=status.HTTP_400_BAD_REQUEST)
        try:
            with transaction.atomic():
                user = get_user_model().objects.create_user(username=email, email=email, password=password)
                return session_response(user, status.HTTP_201_CREATED)
        except IntegrityError:
            if get_user_model().objects.filter(username=email).exists():
                return Response(status=status.HTTP_409_CONFLICT)
            raise


@api_view(["GET"])
def current_account(request):
    return Response(account_data(request.user), headers={"Cache-Control": "no-store"})


@api_view(["PUT"])
def save_result(request, lesson):
    correct = request.data.get("correct") if isinstance(request.data, dict) else None
    if type(correct) is not bool or len(lesson) > 64:
        return Response(status=status.HTTP_400_BAD_REQUEST)
    QuizResult.objects.update_or_create(learner=request.user, lesson=lesson, defaults={"correct": correct})
    return Response(status=status.HTTP_204_NO_CONTENT)


@api_view(["PUT"])
def set_lesson_saved(request, lesson):
    saved = request.data.get("saved") if isinstance(request.data, dict) else None
    if type(saved) is not bool or len(lesson) > 64:
        return Response(status=status.HTTP_400_BAD_REQUEST)
    if saved:
        SavedLesson.objects.get_or_create(learner=request.user, lesson=lesson)
    else:
        SavedLesson.objects.filter(learner=request.user, lesson=lesson).delete()
    return Response(status=status.HTTP_204_NO_CONTENT)
