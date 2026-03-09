const path = require("path");

const root = path.resolve(__dirname, "..", "..");
const pm2LogDir = path.join(root, ".runtime", "pm2");

module.exports = {
  apps: [
    {
      name: "sbqc-dataapi",
      cwd: path.join(root, "DataAPI"),
      script: "data_serv.js",
      interpreter: "node",
      watch: false,
      env: {
        NODE_ENV: "development"
      },
      out_file: path.join(pm2LogDir, "dataapi.out.log"),
      error_file: path.join(pm2LogDir, "dataapi.err.log"),
      merge_logs: true,
      time: true
    },
    {
      name: "sbqc-agentx",
      cwd: path.join(root, "AgentX"),
      script: "server.js",
      interpreter: "node",
      watch: false,
      env: {
        NODE_ENV: "development"
      },
      out_file: path.join(pm2LogDir, "agentx.out.log"),
      error_file: path.join(pm2LogDir, "agentx.err.log"),
      merge_logs: true,
      time: true
    }
  ]
};
