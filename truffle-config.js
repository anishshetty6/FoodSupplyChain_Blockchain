module.exports = {
  networks: {
    development: {
      host: "127.0.0.1",     // Ganache GUI / CLI host
      port: 7545,            // Ganache default port (use your Ganache port)
      network_id: "*",       // match any network id
    },
  },
  compilers: {
    solc: {
      version: "0.8.19",     // match your contract pragma
    }
  }
};
