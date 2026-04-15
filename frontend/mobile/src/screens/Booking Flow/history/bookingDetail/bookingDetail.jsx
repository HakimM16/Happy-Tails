import { useEffect, useMemo, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import "./bookingDetail.css";

const API_BASE = "http://localhost:3000";

function getAuthHeaders() {
  return {
    "Content-Type": "application/json",
    "X-User-Id": localStorage.getItem("userID") || "",
    "X-User-Role": localStorage.getItem("userRole") || "",
  };
}

function toDate(dateStr) {
  return new Date(String(dateStr).replace(" ", "T"));
}

function formatDate(dateStr) {
  return toDate(dateStr).toLocaleDateString("en-GB", {
    weekday: "long",
    day: "numeric",
    month: "long",
    year: "numeric",
  });
}

function formatDateShort(dateStr) {
  return toDate(dateStr).toLocaleDateString("en-GB", {
    day: "numeric",
    month: "short",
    year: "numeric",
  });
}

function formatTime(dateStr) {
  return toDate(dateStr).toLocaleTimeString("en-GB", {
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  });
}

function getStatusLabel(status) {
  const s = String(status || "").toLowerCase();

  if (s === "pending") return "Pending";
  if (s === "accepted") return "Confirmed";
  if (s === "completed") return "Completed";
  if (s === "cancelled") return "Cancelled";
  if (s === "rejected") return "Rejected";

  return status || "Unknown";
}

function getServiceName(item) {
  return item?.serviceName || item?.serviceTypeID || "Service";
}

function getPetName(item) {
  return item?.petName || item?.pet || item?.name || "Pet";
}

function getMinderName(item) {
  const full = [item?.minderFirstName, item?.minderLastName]
    .filter(Boolean)
    .join(" ")
    .trim();
  return full || item?.minderName || "Pet minder";
}

function getLocationText(item) {
  const parts = [item?.street, item?.city, item?.postcode, item?.country].filter(Boolean);
  return parts.length ? parts.join(", ") : "Not provided";
}

function getUniqueDates(bookings) {
  const seen = new Set();

  return bookings
    .map((b) => b.startTime)
    .filter((startTime) => {
      const key = String(startTime).slice(0, 10);
      if (seen.has(key)) return false;
      seen.add(key);
      return true;
    })
    .sort((a, b) => toDate(a) - toDate(b));
}

function formatSelectedTimeLabel(timeLabel) {
  if (!timeLabel || typeof timeLabel !== "string") return "";

  const trimmed = timeLabel.trim();

  if (/^\d{2}:\d{2}$/.test(trimmed)) return trimmed;

  const [timePart, meridiem] = trimmed.split(" ");
  if (!timePart || !meridiem) return trimmed;

  let [hours, minutes] = timePart.split(":").map(Number);

  if (Number.isNaN(hours) || Number.isNaN(minutes)) return trimmed;

  if (meridiem.toUpperCase() === "PM" && hours !== 12) hours += 12;
  if (meridiem.toUpperCase() === "AM" && hours === 12) hours = 0;

  return `${String(hours).padStart(2, "0")}:${String(minutes).padStart(2, "0")}`;
}

function getDisplayedTime(booking) {
  if (booking?.selectedTime) {
    return formatSelectedTimeLabel(booking.selectedTime);
  }

  return booking?.startTime ? formatTime(booking.startTime) : "Not provided";
}

function getPetNotes(item) {
  return item?.petRoutines || item?.routines || item?.petNotes || "No pet notes provided";
}

function formatMeetAndGreetTime(isoStr) {
  if (!isoStr) return "Not arranged";
  const d = new Date(String(isoStr).replace(" ", "T"));
  return d.toLocaleString("en-GB", {
    day: "numeric",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  });
}

function toBoolean(value) {
  if (value === true || value === 1 || value === "1") return true;
  if (typeof value === "string") {
    const lowered = value.toLowerCase();
    if (lowered === "true" || lowered === "yes") return true;
  }
  return false;
}

function getMeetAndGreet(booking) {
  if (!booking) return null;

  const hasMagFields =
    booking.magMeetID ||
    booking.magScheduledTime ||
    booking.magMeetingLinkOrLocation ||
    booking.magStatus ||
    booking.magIsVirtual !== undefined ||
    booking.magNote;

  if (hasMagFields) {
    return {
      meetID: booking.magMeetID || null,
      scheduledTime: booking.magScheduledTime || null,
      isVirtual: toBoolean(booking.magIsVirtual),
      meetingLinkOrLocation: booking.magMeetingLinkOrLocation || null,
      status: booking.magStatus || null,
      note: booking.magNote || null,
    };
  }

  const hasMeetFields =
    booking.meetID ||
    booking.scheduledTime ||
    booking.meetingLinkOrLocation ||
    booking.meetAndGreetStatus ||
    booking.meetStatus ||
    booking.isVirtual !== undefined ||
    booking.meetAndGreetNote ||
    booking.note;

  if (!hasMeetFields) return null;

  return {
    meetID: booking.meetID || null,
    scheduledTime: booking.scheduledTime || null,
    isVirtual: toBoolean(booking.isVirtual),
    meetingLinkOrLocation: booking.meetingLinkOrLocation || null,
    status: booking.meetAndGreetStatus || booking.meetStatus || null,
    note: booking.meetAndGreetNote || booking.note || null,
  };
}

export default function HappyTailsOwnerViewDetails() {
  const navigate = useNavigate();
  const location = useLocation();

  const stateBookings = location.state?.bookings;
  const stateBooking = location.state?.booking;

  const initialBookings = useMemo(() => {
    if (Array.isArray(stateBookings) && stateBookings.length > 0) {
      return [...stateBookings].sort((a, b) => toDate(a.startTime) - toDate(b.startTime));
    }

    if (stateBooking) return [stateBooking];

    return [];
  }, [stateBookings, stateBooking]);

  const [bookings, setBookings] = useState(initialBookings);
  const [showCancelPopup, setShowCancelPopup] = useState(false);
  const [isCancelling, setIsCancelling] = useState(false);

  useEffect(() => {
    setBookings(initialBookings);
  }, [initialBookings]);

  const primary = bookings[0] || null;
  const bookingIDToLoad = primary?.bookingID || stateBooking?.bookingID || null;

  useEffect(() => {
    if (!bookingIDToLoad) return;

    const loadBookingDetails = async () => {
      try {
        const res = await fetch(`${API_BASE}/api/bookings/${bookingIDToLoad}`, {
          method: "GET",
          headers: getAuthHeaders(),
        });

        const data = await res.json().catch(() => null);

        if (!res.ok || !data) return;

        setBookings((prev) => {
          if (Array.isArray(prev) && prev.length > 1) {
            return prev.map((booking) =>
              booking.bookingID === bookingIDToLoad
                ? {
                    ...booking,
                    ...data,
                  }
                : booking
            );
          }

          return [
            {
              ...(prev?.[0] || {}),
              ...data,
            },
          ];
        });
      } catch (err) {
        console.error("Failed to load booking details:", err);
      }
    };

    loadBookingDetails();
  }, [bookingIDToLoad]);

  const uniqueDates = useMemo(() => getUniqueDates(bookings), [bookings]);

  if (!primary) {
    return (
      <div className="mobile-stage">
        <div className="mobile-frame">
          <div className="ovd-screen">
            <header className="ovd-header">
              <button
                className="ovd-back"
                type="button"
                onClick={() => navigate("/ownerBooking")}
              >
                ←
              </button>
              <h1 className="ovd-title">Booking Details</h1>
            </header>

            <div className="ovd-body">
              <div className="ovd-empty-card">
                <p className="ovd-empty-text">No booking details were provided.</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  const serviceName = getServiceName(primary);
  const petName = getPetName(primary);
  const minderName = getMinderName(primary);
  const statusLabel = getStatusLabel(primary?.status);
  const locationText = getLocationText(primary);
  const notes = getPetNotes(primary);
  const meetAndGreet = getMeetAndGreet(primary);

  const subtotal = bookings.reduce((sum, b) => sum + Number(b.totalCost || 0), 0);
  const platformFee = Number((subtotal * 0.05).toFixed(2));
  const total = Number((subtotal + platformFee).toFixed(2));

  const statusLower = String(primary?.status || "").toLowerCase();
  const canCancel = !["cancelled", "completed", "rejected"].includes(statusLower);

  const handleCancelBooking = async () => {
    try {
      setIsCancelling(true);

      const res = await fetch(`${API_BASE}/api/bookings/${primary.bookingID}/cancel`, {
        method: "PATCH",
        headers: getAuthHeaders(),
        body: JSON.stringify({
          cancellationReason: "Cancelled by pet owner",
        }),
      });

      const data = await res.json().catch(() => ({}));

      if (!res.ok) {
        throw new Error(data.error || "Failed to cancel booking.");
      }

      setShowCancelPopup(false);
      navigate("/ownerBooking");
    } catch (err) {
      alert(err.message || "Could not cancel booking.");
    } finally {
      setIsCancelling(false);
    }
  };

  return (
    <div className="mobile-stage">
      <div className="mobile-frame">
        <div className="ovd-screen">
          <header className="ovd-header">
            <button
              className="ovd-back"
              type="button"
              onClick={() => navigate("/ownerBooking")}
            >
              ←
            </button>
            <h1 className="ovd-title">Booking Details</h1>
          </header>

          <div className="ovd-scroll">
            <div className="ovd-body">
              <section className="ovd-hero-card">
                <div className="ovd-hero-top">
                  <div>
                    <span className="ovd-eyebrow">Your Booking</span>
                    <h2 className="ovd-hero-title">{serviceName}</h2>
                  </div>

                  <div className="ovd-hero-actions">
                    <button
                      className="ovd-flag-btn"
                      type="button"
                      onClick={() =>
                        navigate("/raiseDispute", {
                          state: { booking: primary, bookings, grouped: bookings.length > 1 },
                        })
                      }
                      aria-label="Raise dispute"
                      title="Raise dispute"
                    >
                      ⚑
                    </button>

                    <span className={`ovd-status ovd-status--${statusLower}`}>
                      {statusLabel}
                    </span>
                  </div>
                </div>

                <div className="ovd-hero-meta">
                  <div className="ovd-chip">Minder: {minderName}</div>
                  <div className="ovd-chip">Pet: {petName}</div>
                  <div className="ovd-chip">Time: {getDisplayedTime(primary)}</div>
                </div>
              </section>

              <section className="ovd-card">
                <h3 className="ovd-card-title">Booking Information</h3>

                <div className="ovd-row">
                  <span className="ovd-label">Service</span>
                  <span className="ovd-value">{serviceName}</span>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Minder</span>
                  <span className="ovd-value">{minderName}</span>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Pet</span>
                  <span className="ovd-value">{petName}</span>
                </div>

                <div className="ovd-row ovd-row--top">
                  <span className="ovd-label">Dates</span>
                  <div className="ovd-value ovd-value--stack">
                    {uniqueDates.map((dateStr) => (
                      <span key={dateStr}>{formatDate(dateStr)}</span>
                    ))}
                  </div>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Chosen time</span>
                  <span className="ovd-value">{getDisplayedTime(primary)}</span>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Location</span>
                  <span className="ovd-value ovd-value--wrap">{locationText}</span>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Status</span>
                  <span className="ovd-value">{statusLabel}</span>
                </div>
              </section>

              <section className="ovd-card">
                <h3 className="ovd-card-title">Pet Notes</h3>
                <p className="ovd-notes">{notes}</p>
              </section>

              <section className="ovd-card">
                <h3 className="ovd-card-title">Meet &amp; Greet</h3>

                {meetAndGreet ? (
                  <>
                    <div className="ovd-row">
                      <span className="ovd-label">Scheduled</span>
                      <span className="ovd-value">
                        {formatMeetAndGreetTime(meetAndGreet.scheduledTime)}
                      </span>
                    </div>

                    <div className="ovd-row">
                      <span className="ovd-label">Type</span>
                      <span className="ovd-value">
                        {meetAndGreet.isVirtual ? "Virtual" : "In-person"}
                      </span>
                    </div>

                    <div className="ovd-row">
                      <span className="ovd-label">
                        {meetAndGreet.isVirtual ? "Meeting Link" : "Location"}
                      </span>
                      <span className="ovd-value ovd-value--wrap">
                        {meetAndGreet.meetingLinkOrLocation || "To be confirmed"}
                      </span>
                    </div>

                    {meetAndGreet.note && (
                      <div className="ovd-row ovd-row--top">
                        <span className="ovd-label">Note</span>
                        <span className="ovd-value ovd-value--wrap">{meetAndGreet.note}</span>
                      </div>
                    )}

                    {meetAndGreet.status && (
                      <div className="ovd-row">
                        <span className="ovd-label">Status</span>
                        <span className="ovd-value">{meetAndGreet.status}</span>
                      </div>
                    )}
                  </>
                ) : (
                  <p className="ovd-notes">No meet &amp; greet arranged.</p>
                )}
              </section>

              <section className="ovd-card">
                <h3 className="ovd-card-title">Price Summary</h3>

                <div className="ovd-row">
                  <span className="ovd-label">Dates booked</span>
                  <span className="ovd-value">{uniqueDates.length}</span>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Booking subtotal</span>
                  <span className="ovd-value">£{subtotal.toFixed(2)}</span>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Platform fee (5%)</span>
                  <span className="ovd-value">£{platformFee.toFixed(2)}</span>
                </div>

                <div className="ovd-row ovd-row--top">
                  <span className="ovd-label">Booked dates</span>
                  <div className="ovd-value ovd-value--stack">
                    {uniqueDates.map((dateStr) => (
                      <span key={`short-${dateStr}`}>{formatDateShort(dateStr)}</span>
                    ))}
                  </div>
                </div>

                <div className="ovd-row">
                  <span className="ovd-label">Total</span>
                  <span className="ovd-value ovd-value--total">£{total.toFixed(2)}</span>
                </div>
              </section>

              {canCancel && (
                <button
                  className="ovd-cancel-btn"
                  type="button"
                  onClick={() => setShowCancelPopup(true)}
                >
                  Cancel Booking
                </button>
              )}
            </div>
          </div>

          <div className="ovd-footer">
            <button
              className="ovd-primary-btn"
              type="button"
              onClick={() => navigate("/ownerBooking")}
            >
              Back to Bookings
            </button>
          </div>

          {showCancelPopup && (
            <div className="ovd-modal-overlay" onClick={() => setShowCancelPopup(false)}>
              <div className="ovd-modal" onClick={(e) => e.stopPropagation()}>
                <h3 className="ovd-modal-title">Cancel booking?</h3>
                <p className="ovd-modal-text">
                  Are you sure you want to cancel this booking?
                </p>

                <div className="ovd-modal-actions">
                  <button
                    className="ovd-modal-btn ovd-modal-btn--secondary"
                    type="button"
                    onClick={() => setShowCancelPopup(false)}
                    disabled={isCancelling}
                  >
                    No
                  </button>

                  <button
                    className="ovd-modal-btn ovd-modal-btn--danger"
                    type="button"
                    onClick={handleCancelBooking}
                    disabled={isCancelling}
                  >
                    {isCancelling ? "Cancelling..." : "Yes, Cancel"}
                  </button>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}