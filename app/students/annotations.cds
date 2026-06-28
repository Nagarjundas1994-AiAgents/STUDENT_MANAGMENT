using StudentService from '../../srv/student-service';

////////////////////////////////////////////////////////////////////////////
//  Students — List Report + Object Page
////////////////////////////////////////////////////////////////////////////
annotate StudentService.Students with @(

  // ---- List Report: filter bar ----
  UI.SelectionFields: [ firstName, lastName, department_ID, status_code ],

  // ---- List Report: table columns ----
  UI.LineItem: [
    { $Type: 'UI.DataField', Value: studentNumber, ![@UI.Importance]: #High },
    { $Type: 'UI.DataField', Value: firstName },
    { $Type: 'UI.DataField', Value: lastName,  ![@UI.Importance]: #High },
    { $Type: 'UI.DataField', Value: email },
    { $Type: 'UI.DataField', Value: department_ID },
    { $Type: 'UI.DataField', Value: status_code },
    { $Type: 'UI.DataField', Value: gpa },
    { $Type: 'UI.DataFieldForAction', Action: 'StudentService.graduate', Label: 'Graduate' }
  ],

  // ---- Object Page header ----
  UI.HeaderInfo: {
    TypeName      : 'Student',
    TypeNamePlural: 'Students',
    Title         : { $Type: 'UI.DataField', Value: firstName },
    Description   : { $Type: 'UI.DataField', Value: lastName }
  },
  UI.HeaderFacets: [
    { $Type: 'UI.ReferenceFacet', Target: '@UI.FieldGroup#Key', Label: 'Overview' }
  ],

  // ---- Object Page body ----
  UI.Facets: [
    {
      $Type : 'UI.ReferenceFacet',
      ID    : 'GeneralInfo',
      Label : 'General Information',
      Target: '@UI.FieldGroup#General'
    },
    {
      $Type : 'UI.ReferenceFacet',
      ID    : 'Enrollments',
      Label : 'Enrollments',
      Target: 'enrollments/@UI.LineItem'
    }
  ],

  UI.FieldGroup #Key: {
    Data: [
      { Value: studentNumber },
      { Value: status_code },
      { Value: gpa }
    ]
  },

  UI.FieldGroup #General: {
    Data: [
      { Value: firstName },
      { Value: lastName },
      { Value: email },
      { Value: dateOfBirth },
      { Value: gender_code },
      { Value: department_ID },
      { Value: status_code },
      { Value: enrollmentDate },
      { Value: gpa }
    ]
  }
);

// Value helps + text rendering for the associations
annotate StudentService.Students with {
  department @(
    Common.Text: department.name,
    Common.TextArrangement: #TextOnly,
    Common.ValueList: {
      CollectionPath: 'Departments',
      Parameters: [
        { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: department_ID, ValueListProperty: 'ID' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
  gender @(
    Common.Text: gender.name,
    Common.TextArrangement: #TextOnly,
    Common.ValueList: {
      CollectionPath: 'Genders',
      Parameters: [
        { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: gender_code, ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
  status @(
    Common.Text: status.name,
    Common.TextArrangement: #TextOnly,
    Common.ValueList: {
      CollectionPath: 'StudentStatus',
      Parameters: [
        { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: status_code, ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
}

////////////////////////////////////////////////////////////////////////////
//  Enrollments — table shown inside the Object Page
////////////////////////////////////////////////////////////////////////////
annotate StudentService.Enrollments with @(
  UI.LineItem: [
    { $Type: 'UI.DataField', Value: course_ID },
    { $Type: 'UI.DataField', Value: semester },
    { $Type: 'UI.DataField', Value: grade }
  ]
);

annotate StudentService.Enrollments with {
  course @(
    Common.Text: course.title,
    Common.TextArrangement: #TextOnly,
    Common.ValueList: {
      CollectionPath: 'Courses',
      Parameters: [
        { $Type: 'Common.ValueListParameterInOut', LocalDataProperty: course_ID, ValueListProperty: 'ID' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'title' }
      ]
    }
  );
}
