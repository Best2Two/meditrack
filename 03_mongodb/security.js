use('meditrack');

// Read-only clinical role
db.createRole({
  role: 'clinicalRead',
  privileges: [
    { resource: { db: 'meditrack', collection: 'medical_records' }, actions: ['find'] }
  ],
  roles: []
});

// Researcher view: hides patient_id, doctor_id, and free-text notes
db.createView('v_research_records', 'medical_records', [
  { $project: { patient_id: 0, notes: 0, doctor_id: 0 } }
]);

db.createUser({
  user: 'researcher',
  pwd: 'researcher123',
  roles: [{ role: 'read', db: 'meditrack' }]
});
