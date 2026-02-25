const { execSync } = require('child_process');

try {
  const result = execSync('flutter analyze', { encoding: 'utf8' });
  console.log(result);
} catch (error) {
  console.log(error.stdout);
}
