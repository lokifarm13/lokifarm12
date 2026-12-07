const students = ['Mikhail', 'Anna', 'Ivan'];

console.log(`Node.js ${process.version} в контейнере ${require('os').hostname()}`);
students.forEach((name, i) => console.log(`${i + 1}. Привет, ${name}!`));
console.log('Всего студентов:', students.length);
