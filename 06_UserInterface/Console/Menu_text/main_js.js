// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py; the whole of stdin is read once
// (a readline interface per question loses piped lines) and the answers are taken from it line by line.
const fs = require('fs');

const lines = fs.readFileSync(0, 'utf8').split('\n');
let next = 0;

async function menuSelect(choices) {
  if (choices.length === 0) return '';

  const prompt = choices.reduce((promptPart, choice, i) => {
    return promptPart += `${i + 1}: ${choice}\n`;
  }, '');

  let inputChoice = -1;
  while (inputChoice < 1 || inputChoice > choices.length) {
    inputChoice = await getSelection(`\n   M E N U\n\n${prompt}\nEnter your choice 1 - ${choices.length} : `);
    if (inputChoice === null) return 'Exit';
  }

  return choices[inputChoice - 1];
}

function getSelection(prompt) {
  return new Promise((resolve) => {
    process.stdout.write(prompt);
    if (next >= lines.length) return resolve(null);
    const response = lines[next++].trim();
    resolve(/^[+-]?\d+$/.test(response) ? parseInt(response) : -1);
  });
}

const choices = ['fee fie', 'huff and puff', 'mirror mirror', 'tick tock', 'Exit'];

async function main() {
  while (true) {
    const answer = await menuSelect(choices);
    if (answer === 'Exit') {
      process.stdout.write('\nGoodbye!\n');
      break;
    }
    process.stdout.write(`\nYou chose : ${answer}\n`);
  }
}
main();
