// Which commit this copy of the studio was made from, when it was made as one file and so came without the example pictures; '' in a git clone.
const fs = require('fs'), path = require('path');
const said = fs.readFileSync(path.join(__dirname, 'copy-of.txt'), 'utf8').match(/^commit: ([0-9a-f]{40})$/m);
module.exports = { commit: said ? said[1] : '' };
