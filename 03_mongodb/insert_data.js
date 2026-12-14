use('meditrack');

db.medical_records.drop();

const specialties = ['Cardiology','Pediatrics','Endocrinology','Dermatology'];
let docs = [];

for (let i = 1; i <= 100; i++) {
  const patient_id = ((i - 1) % 49) + 1;
  const doctor_id = ((i - 1) % 7) + 1;
  const specialty = specialties[(i - 1) % 4];

  let d = {
    patient_id: patient_id,
    appointment_id: i,
    doctor_id: doctor_id,
    visit_date: new Date(Date.now() - (100 - i) * 86400000),
    specialty: specialty,
    vitals: {
      bp_systolic: 120 + (i % 30),
      bp_diastolic: 80 + (i % 15),
      heart_rate: 70 + (i % 20),
      temperature: 36.5 + (i % 5) * 0.1,
      weight_kg: 50 + (i % 40)
    },
    diagnoses: [
      { code: (i % 3 === 0 ? 'E11.9' : 'I10'),
        description: (i % 3 === 0 ? 'Type 2 diabetes mellitus' : 'Hypertension') }
    ],
    lab_results: [
      { test: 'HbA1c',
        value: (i % 3 === 0 ? 7.2 : 5.5),
        unit: '%',
        ref_range: '<5.7',
        flag: (i % 3 === 0 ? 'H' : 'N') }
    ],
    notes: 'Sample visit ' + i
  };

  if (specialty === 'Cardiology') d.ecg = { rhythm: 'Normal', bpm: 70 + (i % 20) };
  if (specialty === 'Pediatrics') d.growth = { height_cm: 100 + (i % 40), weight_kg: 20 + (i % 15) };

  docs.push(d);
}

db.medical_records.insertMany(docs);
print('Inserted ' + docs.length + ' documents');
