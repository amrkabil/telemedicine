from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import os
import uuid
import psycopg2
from psycopg2.extras import RealDictCursor

app = FastAPI(title="Telemedicine Consultation & Records API")

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_NAME = os.getenv("DB_NAME", "telemedicine")
DB_USER = os.getenv("DB_USER", "telemed_admin")
DB_PASS = os.getenv("DB_PASS", "mock_local_pass")


def get_conn():
    return psycopg2.connect(
        host=DB_HOST, dbname=DB_NAME, user=DB_USER, password=DB_PASS, sslmode=os.getenv("DB_SSLMODE", "prefer")
    )


class AppointmentIn(BaseModel):
    patient_code: str
    doctor_name: str
    scheduled_at: str


@app.get("/health")
def health():
    return {"status": "ok", "service": "consultation-api"}


@app.get("/appointments")
def list_appointments():
    try:
        with get_conn() as conn, conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute("SELECT * FROM appointments ORDER BY id DESC LIMIT 20;")
            return {"appointments": cur.fetchall()}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/appointments")
def create_appointment(appt: AppointmentIn):
    room_id = f"webrtc-{uuid.uuid4().hex[:8]}"
    try:
        with get_conn() as conn, conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute(
                "INSERT INTO appointments (patient_code, doctor_name, scheduled_at, room_id) VALUES (%s, %s, %s, %s) RETURNING *;",
                (appt.patient_code, appt.doctor_name, appt.scheduled_at, room_id),
            )
            row = cur.fetchone()
            conn.commit()
            return {"appointment": row, "encryption": "DTLS-SRTP (WebRTC E2EE)"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/prescriptions/{patient_code}")
def get_prescriptions(patient_code: str):
    try:
        with get_conn() as conn, conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute("SELECT * FROM prescriptions WHERE patient_code = %s;", (patient_code,))
            return {"prescriptions": cur.fetchall()}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
