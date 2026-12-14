use('meditrack');

// M2: all visits of patient 5, newest first
db.medical_records.find(
  { patient_id: 5 },
  { _id: 0, visit_date: 1, specialty: 1, 'diagnoses.code': 1 }
).sort({ visit_date: -1 });

// M3: systolic BP > 140
db.medical_records.find({ 'vitals.bp_systolic': { $gt: 140 } });

// M4: HbA1c >= 6.5 using $elemMatch
db.medical_records.find({
  lab_results: { $elemMatch: { test: 'HbA1c', value: { $gte: 6.5 } } }
});

// M5: diagnosis code starts with E11
db.medical_records.find({ 'diagnoses.code': { $regex: '^E11' } });

// M6: append lab result and set follow_up_date
db.medical_records.updateOne(
  { appointment_id: 1 },
  {
    $push: { lab_results: { test: 'Glucose', value: 110, unit: 'mg/dL', ref_range: '70-99', flag: 'H' } },
    $set: { follow_up_date: new Date() }
  }
);

// M7: visits with ECG
db.medical_records.find({ ecg: { $exists: true } });

// M8: compound index for M2
db.medical_records.createIndex({ patient_id: 1, visit_date: -1 });
db.medical_records.find({ patient_id: 5 }).sort({ visit_date: -1 }).explain('executionStats');
