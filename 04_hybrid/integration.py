import os
import sqlite3
import pymongo

DB_PATH = os.path.join(os.path.dirname(__file__), '..', 'meditrack.db')

def run_hybrid_report():
    # 1) SQL: scheduled appointments in next 7 days
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    cur = conn.cursor()

    cur.execute("""
    SELECT a.appt_id, a.appt_datetime, p.patient_id,
           p.first_name || ' ' || p.last_name AS patient,
           d.doctor_name
    FROM appointments a
    JOIN patients p ON a.patient_id = p.patient_id
    JOIN doctors d ON a.doctor_id = d.doctor_id
    WHERE a.status = 'Scheduled'
      AND date(a.appt_datetime) BETWEEN date('now') AND date('now','+7 days')
    """)
    rows = cur.fetchall()
    patient_ids = [r['patient_id'] for r in rows]
    conn.close()

    # 2) Mongo: only those patients, latest HbA1c >= 6.5
    client = pymongo.MongoClient('mongodb://localhost:27017')
    col = client.meditrack.medical_records

    pipeline = [
      { "$match": { "patient_id": { "$in": patient_ids } } },
      { "$unwind": "$lab_results" },
      { "$match": { "lab_results.test": "HbA1c" } },
      { "$sort": { "visit_date": -1 } },
      { "$group": {
          "_id": "$patient_id",
          "latest_hba1c": { "$first": "$lab_results.value" },
          "visit_date": { "$first": "$visit_date" }
      }},
      { "$match": { "latest_hba1c": { "$gte": 6.5 } } }
    ]

    latest = {d['_id']: d for d in col.aggregate(pipeline)}

    # 3) Combine in Python
    print(f"{'Patient':<18} | {'Appointment Date':<16} | {'Doctor':<12} | {'Latest HbA1c'}")
    print("-" * 65)
    for r in rows:
        if r['patient_id'] in latest:
            print(f"{r['patient']:<18} | {r['appt_datetime']:<16} | {r['doctor_name']:<12} | {latest[r['patient_id']]['latest_hba1c']}%")

if __name__ == '__main__':
    run_hybrid_report()
