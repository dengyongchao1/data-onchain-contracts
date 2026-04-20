// scripts/deploy.ts
import { ethers, run } from 'hardhat'

async function main() {
  const [deployer] = await ethers.getSigners()
  console.log('deployer:', deployer.address)

  const Vault = await ethers.getContractFactory('DataVault')
  const vault = await Vault.deploy()
  await vault.waitForDeployment()
  const vaultAddr = await vault.getAddress()
  console.log('DataVault  @', vaultAddr)

  const Logger = await ethers.getContractFactory('DataLogger')
  const logger = await Logger.deploy()
  await logger.waitForDeployment()
  const loggerAddr = await logger.getAddress()
  console.log('DataLogger @', loggerAddr)

  // 等待几个区块再上传源码做开源验证
  await new Promise((r) => setTimeout(r, 30_000))

  try {
    await run('verify:verify', { address: vaultAddr, constructorArguments: [] })
    await run('verify:verify', { address: loggerAddr, constructorArguments: [] })
  } catch (e) {
    console.warn('verify failed (可稍后手动 verify):', (e as Error).message)
  }
}

main().catch((e) => {
  console.error(e)
  process.exit(1)
})
