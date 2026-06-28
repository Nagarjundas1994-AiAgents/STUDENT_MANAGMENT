const cds = require('@sap/cds')

/**
 * Custom business logic for the Student service.
 *  - auto-generates a Student No. on create
 *  - validates the email address
 *  - implements the bound `graduate` action
 */
module.exports = class StudentService extends cds.ApplicationService {
  async init() {
    const { Students } = this.entities

    // Auto-assign a student number + basic validation before saving a (draft) student
    this.before(['CREATE', 'UPDATE'], 'Students', async (req) => {
      const s = req.data

      if (s.email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(s.email)) {
        req.error(400, `"${s.email}" is not a valid email address`, 'email')
      }

      if (req.event === 'CREATE' && !s.studentNumber) {
        const { max } = await SELECT.one`max(studentNumber) as max`.from(Students)
        const next = (max ? parseInt(String(max).replace(/\D/g, ''), 10) : 1000) + 1
        s.studentNumber = `S${next}`
      }
    })

    // Bound action: mark a student as graduated
    this.on('graduate', 'Students', async (req) => {
      const { ID } = req.params[req.params.length - 1]
      await UPDATE(Students, ID).with({ status_code: 'GRADUATED' })
      return SELECT.one.from(Students, ID)
    })

    return super.init()
  }
}
