use('meditrack');

// A1: average systolic/diastolic BP per patient over last 6 months
db.medical_records.aggregate([
  { $match: { visit_date: { $gte: new Date(Date.now() - 180*86400000) } } },
  { $group: {
      _id: '$patient_id',
      avg_systolic: { $avg: '$vitals.bp_systolic' },
      avg_diastolic: { $avg: '$vitals.bp_diastolic' }
  }},
  { $sort: { avg_systolic: -1 } }
]);

// A2: top 5 diagnoses
db.medical_records.aggregate([
  { $unwind: '$diagnoses' },
  { $group: { _id: { code: '$diagnoses.code', description: '$diagnoses.description' }, count: { $sum: 1 } } },
  { $sort: { count: -1 } },
  { $limit: 5 }
]);

// A3: abnormal lab results per test
db.medical_records.aggregate([
  { $unwind: '$lab_results' },
  { $match: { 'lab_results.flag': 'H' } },
  { $group: {
      _id: '$lab_results.test',
      abnormal_count: { $sum: 1 },
      distinct_patients: { $addToSet: '$patient_id' }
  }},
  { $project: { abnormal_count: 1, patient_count: { $size: '$distinct_patients' } } },
  { $sort: { abnormal_count: -1 } }
]);
