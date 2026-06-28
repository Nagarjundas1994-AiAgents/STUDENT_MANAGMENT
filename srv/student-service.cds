using sap.capire.student as my from '../db/schema';

/**
 * The OData V4 service consumed by the Fiori Elements UI.
 * Exposed at /student (see @path).
 */
service StudentService @(path: '/student') {

  @odata.draft.enabled
  entity Students    as projection on my.Students;

  entity Enrollments as projection on my.Enrollments;
  entity Departments as projection on my.Departments;
  entity Courses     as projection on my.Courses;

  @readonly entity Genders        as projection on my.Genders;
  @readonly entity StudentStatus  as projection on my.StudentStatus;

  // Bound action: graduate a student (sets status = GRADUATED)
  extend entity Students with actions {
    action graduate() returns Students;
  };
}
