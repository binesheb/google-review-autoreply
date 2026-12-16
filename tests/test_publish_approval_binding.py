import hashlib

import pytest
from fastapi import HTTPException

from app.api import reviews as review_api
from app.api.reviews import ActionRequest
from app.core.config import settings
from app.models import AIDraft, Approval, Location, Organization, Review


def seed_review(db, response="Thanks for your feedback."):
    org = Organization(name="Approval Test Org")
    db.add(org)
    db.flush()
    location = Location(organization_id=org.id, display_name="Test Location")
    db.add(location)
    db.flush()
    review = Review(
        location_id=location.id,
        source_name="accounts/1/locations/1/reviews/1",
        source_review_id="review-1",
        rating=5,
        comment="Excellent",
    )
    db.add(review)
    db.flush()
    draft = AIDraft(
        review_id=review.id,
        model="test-model",
        response_text=response,
        safety_passed=True,
        auto_eligible=False,
    )
    db.add(draft)
    db.commit()
    db.refresh(review)
    db.refresh(draft)
    return review, draft


def configure_google(monkeypatch):
    monkeypatch.setattr(settings, "google_enabled", True)
    monkeypatch.setattr(settings, "google_access_token", "test-token")
    monkeypatch.setattr(settings, "auto_publish_enabled", False)
    monkeypatch.setattr(settings, "automation_paused", True)


def test_approval_is_bound_to_exact_draft_and_digest(db, monkeypatch):
    review, first = seed_review(db)
    configure_google(monkeypatch)
    published = []

    class FakeGoogleClient:
        def __init__(self, token):
            assert token == "test-token"

        def update_reply(self, source_name, response_text):
            published.append((source_name, response_text))
            return {"ok": True}

    monkeypatch.setattr(review_api, "GoogleBusinessProfileClient", FakeGoogleClient)

    review_api.approve(review.id, ActionRequest(comment="approved"), db, "manager")
    approval = db.query(Approval).filter_by(review_id=review.id, action="approve").one()
    assert approval.draft_id == first.id
    assert approval.response_digest == hashlib.sha256(first.response_text.encode()).hexdigest()

    second = AIDraft(
        review_id=review.id,
        model="test-model",
        response_text="A different, unapproved response.",
        safety_passed=True,
        auto_eligible=False,
    )
    db.add(second)
    db.commit()

    with pytest.raises(HTTPException) as exc:
        review_api.publish(review.id, ActionRequest(), db, "publisher")
    assert exc.value.status_code == 403
    assert published == []


def test_current_draft_must_match_approved_digest(db, monkeypatch):
    review, draft = seed_review(db)
    configure_google(monkeypatch)
    published = []

    class FakeGoogleClient:
        def __init__(self, token):
            pass

        def update_reply(self, source_name, response_text):
            published.append(response_text)
            return {"ok": True}

    monkeypatch.setattr(review_api, "GoogleBusinessProfileClient", FakeGoogleClient)
    review_api.approve(review.id, ActionRequest(), db, "manager")
    draft.response_text = "Tampered after approval"
    db.commit()

    with pytest.raises(HTTPException) as exc:
        review_api.publish(review.id, ActionRequest(), db, "publisher")
    assert exc.value.status_code == 403
    assert published == []


def test_exactly_approved_draft_can_publish(db, monkeypatch):
    review, draft = seed_review(db, "Approved exact response")
    configure_google(monkeypatch)
    published = []

    class FakeGoogleClient:
        def __init__(self, token):
            pass

        def update_reply(self, source_name, response_text):
            published.append(response_text)
            return {"ok": True}

    monkeypatch.setattr(review_api, "GoogleBusinessProfileClient", FakeGoogleClient)
    review_api.approve(review.id, ActionRequest(), db, "manager")
    result = review_api.publish(review.id, ActionRequest(), db, "publisher")

    assert result["status"] == "published"
    assert published == ["Approved exact response"]
    audit = db.query(review_api.AuditLog).filter_by(action="owner_reply_published").one()
    assert f"draft_id={draft.id}" in audit.detail
    assert "response_sha256=" in audit.detail
