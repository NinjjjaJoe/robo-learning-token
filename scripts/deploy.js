const hre = require("hardhat");

async function main() {
  console.log("🤖 Deploying Robo-Learning Token (RLT) contracts...\n");

  // Deploy RLT Token
  console.log("💰 Deploying RoboLearningToken...");
  const RLT = await hre.ethers.getContractFactory("RoboLearningToken");
  const rlt = await RLT.deploy();
  await rlt.waitForDeployment();
  const rltAddress = await rlt.getAddress();
  console.log("✅ RLT:", rltAddress);

  // Deploy ProofOfTask
  console.log("\n🎯 Deploying ProofOfTask...");
  const ProofOfTask = await hre.ethers.getContractFactory("ProofOfTask");
  const pot = await ProofOfTask.deploy(rltAddress);
  await pot.waitForDeployment();
  const potAddress = await pot.getAddress();
  console.log("✅ ProofOfTask:", potAddress);

  // Deploy DataMarketplace
  console.log("\n📊 Deploying DataMarketplace...");
  const DataMarketplace = await hre.ethers.getContractFactory("DataMarketplace");
  const marketplace = await DataMarketplace.deploy(rltAddress);
  await marketplace.waitForDeployment();
  const marketplaceAddress = await marketplace.getAddress();
  console.log("✅ DataMarketplace:", marketplaceAddress);

  // Deploy AchievementNFT
  console.log("\n🏆 Deploying AchievementNFT...");
  const AchievementNFT = await hre.ethers.getContractFactory("AchievementNFT");
  const achievements = await AchievementNFT.deploy();
  await achievements.waitForDeployment();
  const achievementsAddress = await achievements.getAddress();
  console.log("✅ AchievementNFT:", achievementsAddress);

  // Deploy Leaderboard
  console.log("\n📈 Deploying Leaderboard...");
  const Leaderboard = await hre.ethers.getContractFactory("Leaderboard");
  const leaderboard = await Leaderboard.deploy();
  await leaderboard.waitForDeployment();
  const leaderboardAddress = await leaderboard.getAddress();
  console.log("✅ Leaderboard:", leaderboardAddress);

  // Link contracts
  console.log("\n🔗 Linking contracts...");
  await rlt.setContracts(potAddress, marketplaceAddress);
  console.log("✅ Contracts linked");

  console.log("\n🎉 Deployment complete!\n");
  console.log("📝 Addresses:");
  console.log("  RLT:", rltAddress);
  console.log("  ProofOfTask:", potAddress);
  console.log("  DataMarketplace:", marketplaceAddress);
  console.log("  AchievementNFT:", achievementsAddress);
  console.log("  Leaderboard:", leaderboardAddress);

  // Save
  const fs = require("fs");
  fs.writeFileSync("./deployment.json", JSON.stringify({
    rlt: rltAddress,
    proofOfTask: potAddress,
    dataMarketplace: marketplaceAddress,
    achievementNFT: achievementsAddress,
    leaderboard: leaderboardAddress
  }, null, 2));
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
