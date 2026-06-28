namespace sap.capire.student;

using { cuid, managed } from '@sap/cds/common';

/**
 * Main entity — a Student.
 * Draft-enabled in the service so Fiori Elements gives full Create/Edit/Delete.
 */
@odata.draft.enabled
entity Students : cuid, managed {
  studentNumber  : String(10)  @title: 'Student No.';
  firstName      : String(50)  @title: 'First Name'  @mandatory;
  lastName       : String(50)  @title: 'Last Name'   @mandatory;
  email          : String(120) @title: 'Email';
  dateOfBirth    : Date        @title: 'Date of Birth';
  enrollmentDate : Date        @title: 'Enrollment Date'  default $now;
  gpa            : Decimal(3,2) @title: 'GPA'  @assert.range: [0.00, 4.00];

  gender         : Association to Genders        @title: 'Gender';
  status         : Association to StudentStatus   @title: 'Status'  default 'ACTIVE';
  department     : Association to Departments     @title: 'Department';

  // child table shown on the Object Page
  enrollments    : Composition of many Enrollments
                     on enrollments.student = $self;
}

/** A degree-granting Department. */
entity Departments : cuid {
  code     : String(8)   @title: 'Code';
  name     : String(100) @title: 'Department';
  students : Association to many Students on students.department = $self;
}

/** A Course that students can enroll in. */
entity Courses : cuid {
  code    : String(10)  @title: 'Code';
  title   : String(100) @title: 'Course';
  credits : Integer     @title: 'Credits';
}

/** Enrollment line — links a Student to a Course (composition child). */
entity Enrollments : cuid {
  student  : Association to Students  @title: 'Student';
  course   : Association to Courses   @title: 'Course'  @mandatory;
  semester : String(20)  @title: 'Semester';
  grade    : String(2)   @title: 'Grade';
}

// ---- simple code lists (used for value help + readable text) ----

entity Genders {
  key code : String(2)  @title: 'Gender';
  name     : String(20) @title: 'Gender';
}

entity StudentStatus {
  key code : String(10) @title: 'Status';
  name     : String(30) @title: 'Status';
}
