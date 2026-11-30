// runs only on the first start, with an empty data directory
db.getSiblingDB("admin").createUser({
  user: "unifi",
  pwd: process.env.UNIFI_DB_PASSWORD,
  roles: ["clusterMonitor"].concat(
    ["unifi", "unifi_stat", "unifi_audit", "unifi_restore"].map((name) => ({ db: name, role: "dbOwner" })),
  ),
});
