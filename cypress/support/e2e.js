// Cypress E2E Support File
// Custom commands and global configuration

// Disable uncaught exception handling to prevent tests from failing on app errors
Cypress.on('uncaught:exception', (err, runnable) => {
  // Return false to prevent Cypress from failing the test
  return false;
});
