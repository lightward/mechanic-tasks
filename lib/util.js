const Ajv = require('ajv').default;
const fs = require('fs');
const glob = require('glob');
const sortJson = require('sort-json');

const taskSchema = require('./task_schema.json');

const tagsForNamePrefix = [
  'Advanced',
  'Demonstration',
  'Report Toaster',
  'Tutorial',
];

module.exports = {};

module.exports.validateTasks = () => {
  const ajv = new Ajv({async: false});
  const validateTask = ajv.compile(taskSchema);

  const tasks = glob.sync('tasks/*.json');

  tasks.forEach((taskPath) => {
    const taskJson = fs.readFileSync(taskPath, 'UTF-8');
    const task = JSON.parse(taskJson);

    if (!validateTask(task)) {
      for (const err of validateTask.errors) {
        console.log(err);
      }

      throw `Found an invalid task JSON file in ${taskPath}`;
    }

    if (task.shopifyql_events?.length) {
      const topics = new Set();
      const lines = task.subscriptions_template
        .split('\n')
        .map((s) => s.trim());
      for (const {topic} of task.shopifyql_events) {
        if (
          topics.has(topic) ||
          lines.filter((s) => s === topic).length !== 1
        ) {
          throw `Expected one ShopifyQL event and one subscription for ${topic} in ${taskPath}`;
        }
        topics.add(topic);
      }
    }
  });
};

module.exports.formatJsonFiles = () => {
  const ajv = new Ajv({async: false, removeAdditional: true});
  const validateTask = ajv.compile(taskSchema);

  const tasks = glob.sync('tasks/*.json');

  tasks.forEach((taskPath) => {
    try {
      const taskJson = fs.readFileSync(taskPath, 'UTF-8');
      const task = JSON.parse(taskJson);

      if (task.tags) {
        // forgive people for not getting tag case right
        task.tags = task.tags.map(
          (givenTag) =>
            taskSchema.properties.tags.items.enum.find(
              (validTag) => validTag.toLowerCase() === givenTag.toLowerCase(),
            ) || givenTag,
        );

        // enforce sort order on tags, *after* standardizing casing
        task.tags.sort();

        // standardize task name prefixes, drawing from task tags
        const prefixes = [];
        tagsForNamePrefix.forEach((tag) => {
          if (task.tags.indexOf(tag) !== -1) {
            prefixes.push(tag);
          }
        });
        task.name = task.name.replace(
          /^([^:]*?:\s*)?/,
          prefixes.length > 0 ? `${prefixes.join(', ')}: ` : '',
        );
      }

      // the results of this don't matter (since we test for validity later),
      // so we're not testing the return value here. the only point right now
      // is to *remove* additional properties, potentially coercing this into
      // validity
      validateTask(task);

      // consistent key order, pls
      const sortedTask = sortJson(task, {depth: 1});

      // two-space indentation
      const formattedTaskJson = JSON.stringify(sortedTask, null, 2);

      // write with a trailing newline
      fs.writeFileSync(taskPath, `${formattedTaskJson}\n`);
    } catch (error) {
      throw `Encountered an error formatting ${taskPath}: ${error}`;
    }
  });
};

module.exports.buildDocs = (docsDir = 'docs', options = {}) => {
  if (options.validate !== false) {
    module.exports.validateTasks();
  }

  const tasks = glob.sync('tasks/*.json');
  const taskIndexMdLines = [];
  const tagHash = {};

  if (fs.existsSync(docsDir)) {
    fs.rmSync(docsDir, {recursive: true});
  }

  fs.mkdirSync(docsDir);

  tasks.forEach((taskPath) => {
    try {
      const taskJson = fs.readFileSync(taskPath, 'UTF-8');
      const taskHandle = taskPath.match(/\/([\w-]+)\.json$/)[1];
      const taskDocsDir = `${docsDir}/${taskHandle}`;
      const task = JSON.parse(taskJson);

      fs.mkdirSync(taskDocsDir);

      const description = `${task.docs}`.split(/(\r?\n){2,}/)[0];

      const markdownLinkToTask = `* [${task.name}](./${taskHandle})`;
      taskIndexMdLines.push(markdownLinkToTask);

      const addToTagHash = (tag) => {
        if (!tagHash[tag]) tagHash[tag] = [];
        tagHash[tag].push(markdownLinkToTask);
      };
      task.tags
        ? task.tags.forEach(addToTagHash)
        : addToTagHash('Uncategorized');

      // write script.liquid
      fs.writeFileSync(`${taskDocsDir}/script.liquid`, task.script);

      // build README.md
      let readmeMd = `# ${task.name}`;
      readmeMd += `\n`;

      if (task.tags && task.tags.indexOf('Advanced') !== -1) {
        readmeMd += `\n**🚨 This is an advanced task, intended for technical users. For tasks like these, the Mechanic team only offers support with platform-level issues. For help with task-level issues (e.g. debugging, configuration, customization, monitoring, etc), see [Hire a Mechanic developer](https://learn.mechanic.dev/hire-a-developer).**`;
        readmeMd += `\n`;
      }

      readmeMd += `\nTags: `;
      readmeMd +=
        task.tags && task.tags.length > 0
          ? task.tags.join(', ')
          : '(not tagged!)';
      readmeMd += `\n`;

      if (description) {
        readmeMd += `\n${description}`;
      }

      readmeMd += `\n`;
      readmeMd += `\n* View in the task library: [tasks.mechanic.dev/${taskHandle}](https://tasks.mechanic.dev/${taskHandle})`;
      if (task.shopifyql_events?.length) {
        readmeMd += `\n* [View the task JSON](../../tasks/${taskHandle}.json). Install through the library to set up ShopifyQL events.`;
      } else {
        readmeMd += `\n* Task JSON, for direct import: [task.json](../../tasks/${taskHandle}.json)`;
      }

      const taskFiles = [];

      if (task.script) {
        taskFiles.push('script.liquid');
        fs.writeFileSync(
          `${taskDocsDir}/script.liquid`,
          task.script.trim() + `\n`,
        );
      }

      if (task.online_store_javascript) {
        taskFiles.push('online_store_javascript.js.liquid');
        fs.writeFileSync(
          `${taskDocsDir}/online_store_javascript.js.liquid`,
          task.online_store_javascript.trim() + `\n`,
        );
      }

      if (task.order_status_javascript) {
        taskFiles.push('order_status_javascript.js.liquid');
        fs.writeFileSync(
          `${taskDocsDir}/order_status_javascript.js.liquid`,
          task.order_status_javascript.trim() + `\n`,
        );
      }

      if (taskFiles.length === 1) {
        readmeMd += `\n* Preview task code: [${taskFiles[0]}](./${taskFiles[0]})`;
      } else if (taskFiles.length > 1) {
        readmeMd += `\n* Preview task code:`;

        taskFiles.forEach((file) => {
          readmeMd += `\n  * [${file}](./${file})`;
        });
      }

      if (Object.keys(task.options).length > 0) {
        readmeMd += `\n\n## Default options`;
        readmeMd += `\n\n\`\`\`json\n${JSON.stringify(
          task.options,
          null,
          2,
        )}\n\`\`\``;
        readmeMd += `\n\n[Learn about task options in Mechanic](https://learn.mechanic.dev/core/tasks/options)`;
      }

      if (`${task.subscriptions_template}`.trim()) {
        readmeMd += `\n\n## Subscriptions`;
        readmeMd += `\n\n\`\`\`liquid\n${task.subscriptions_template}\n\`\`\``;
        readmeMd += `\n\n[Learn about event subscriptions in Mechanic](https://learn.mechanic.dev/core/tasks/subscriptions)`;
      }

      if (`${task.docs}`.trim()) {
        readmeMd += `\n\n## Documentation`;
        readmeMd += `\n\n${task.docs}`;
      }

      readmeMd += `\n\n## Installing this task`;
      readmeMd += `\n\nFind this task [in the library at tasks.mechanic.dev](https://tasks.mechanic.dev/${taskHandle}), and use the "Try this task" button.`;
      if (task.shopifyql_events?.length) {
        readmeMd += ` The library lets you create or reuse the [ShopifyQL events](https://learn.mechanic.dev/platform/events/shopifyql) this task needs. Importing JSON alone skips event setup.`;
      } else {
        readmeMd += ` Or, import [this task's JSON export](../../tasks/${taskHandle}.json) – see [Importing and exporting tasks](https://learn.mechanic.dev/core/tasks/import-and-export) to learn how imports work.`;
      }

      readmeMd += `\n\n## Contributions`;
      readmeMd += `\n\nFound a bug? Got an improvement to add? Start here: [../../CONTRIBUTING.md](../../CONTRIBUTING.md).`;

      readmeMd += `\n\n## Task requests`;
      readmeMd += `\n\nHave an idea for a reusable task? [Request a library task](https://mechanic.dev/feedback/?type=task-request) with an example of what should start the task and what it should do.`;

      readmeMd += `\n`;

      fs.writeFileSync(`${taskDocsDir}/README.md`, readmeMd);

      if (!options.silent) {
        process.stdout.write(`.`);
      }
    } catch (error) {
      console.error(`Error during ${taskPath}: ${error}`);
    }
  });

  taskIndexMdLines.sort();

  let taskIndexMd = `# Task documentation index`;
  taskIndexMd += `\n\nThis directory is built automatically. Each task's documentation is generated from the corresponding task export file in [../tasks](../tasks/). To contribute, see [../CONTRIBUTING.md](../CONTRIBUTING.md).`;
  taskIndexMd += `\n\n${taskIndexMdLines.join('\n')}\n`;

  taskIndexMd += `\n\n## Tasks grouped by tags\n`;
  const allTagsSorted = Object.keys(tagHash).sort();
  allTagsSorted.forEach((tag) => {
    tagHash[tag].sort();
    taskIndexMd += `\n### ${tag}\n`;
    taskIndexMd += `\n${tagHash[tag].join('\n')}\n`;
  });

  fs.writeFileSync(`${docsDir}/README.md`, taskIndexMd);

  if (!options.silent) {
    process.stdout.write(`\n`);
  }
};
