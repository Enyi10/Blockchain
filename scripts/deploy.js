async function main() {
  // Deploy GreenToken
  const GreenToken = await ethers.getContractFactory("GreenToken");
  const greenToken = await GreenToken.deploy();
  console.log(`✅ GreenToken deployed to: ${await greenToken.getAddress()}`);

  // Deploy SmartEnvironment with GreenToken address
  const SmartEnvironment = await ethers.getContractFactory("SmartEnvironment");
  const smartEnv = await SmartEnvironment.deploy(await greenToken.getAddress());
  console.log(`✅ SmartEnvironment deployed to: ${await smartEnv.getAddress()}`);
}

main().catch((error) => {
  console.error("❌ Deployment failed:", error);
  process.exitCode = 1;
});
