from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import os
import json
import boto3
import psycopg2

app = FastAPI(title="Wearable Telemetry & Alerting API")

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_NAME = os.getenv("DB_NAME", "telemedicine")
DB_USER = os.getenv("DB_USER", "telemed_admin")
DB_PASS = os.getenv("DB_PASS", "mock_local_pass")
SNS_TOPIC_ARN = os.getenv("SNS_TOPIC_ARN", "")
AWS_REGION = os.getenv("AWS_REGION", "eu-central-1")


class VitalIn(BaseModel):
    patient_code: str
    heart_rate: int
    glucose_mg_dl: int


@app.get("/health")
def health():
    return {"status": "ok", "service": "telemetry-api"}


@app.post("/vitals")
def ingest_vitals(v: VitalIn):
    is_critical = v.heart_rate > 130 or v.glucose_mg_dl < 55 or v.glucose_mg_dl > 250
    try:
        with psycopg2.connect(
            host=DB_HOST, dbname=DB_NAME, user=DB_USER, password=DB_PASS, sslmode=os.getenv("DB_SSLMODE", "prefer")
        ) as conn, conn.cursor() as cur:
            cur.execute(
                "INSERT INTO vital_readings (patient_code, heart_rate, glucose_mg_dl, alert_triggered) VALUES (%s, %s, %s, %s);",
                (v.patient_code, v.heart_rate, v.glucose_mg_dl, is_critical),
            )
            conn.commit()
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"DB error: {e}")

    alert_status = "none"
    if is_critical and SNS_TOPIC_ARN:
        sns = boto3.client("sns", region_name=AWS_REGION)
        msg = {
            "alert": "CRITICAL_VITALS",
            "patient_code": v.patient_code,
            "heart_rate": v.heart_rate,
            "glucose_mg_dl": v.glucose_mg_dl,
        }
        sns.publish(TopicArn=SNS_TOPIC_ARN, Subject="Telemedicine Critical Vital Alert", Message=json.dumps(msg))
        alert_status = "sns_published"

    return {"recorded": True, "critical": is_critical, "alert_status": alert_status}
