# 发布流程

库清单位于 [src/scoop.ui.mobile/Cone.toml](../src/scoop.ui.mobile/Cone.toml)，工具链版本由 [.github/scoop-version](../.github/scoop-version) 固定。示例与库通过本地路径连接，升级库时同步检查示例依赖。

1. 在 [Actions 变量](https://github.com/scoop-lang/scoop-ui-mobile/settings/variables/actions) 中配置 `R2_BUCKET_NAME` 和 `R2_ENDPOINT_URL`。在 [Actions 密钥](https://github.com/scoop-lang/scoop-ui-mobile/settings/secrets/actions) 中设置 `R2_ACCESS_KEY_ID` 与 `R2_SECRET_ACCESS_KEY`。空值及 `SCOOP_RELEASE_NOT_CONFIGURED` 会被上传步骤拒绝。
2. PR 及 main 的 [CI](../.github/workflows/ci.yml) 构建候选包、检查索引并在临时模拟存储中验证上传。需要再次生成候选包时，在 [Release](https://github.com/scoop-lang/scoop-ui-mobile/actions/workflows/release.yml) 中手动运行并传入清单对应的标签名。手动运行只上传 Actions 构件。
3. 正式发布由推送 `scoop/scoop.ui.mobile/v<版本号>` 标签触发。仅对 main 已有成功 CI 的同一个提交打标签，版本和清单必须一致。复用 [scoop-base-cones 发布脚本](https://github.com/scoop-lang/scoop-base-cones/tree/0330ff358900f3d671860cc20cf839df88e2e06bdfcb3e7564b78b6a4370a3d7/scripts/registry) 构建并更新 registry。
4. 用 `scoop pm info scoop:scoop.ui.mobile --refresh` 核对最新版本，再用独立消费者项目验证安装和导入。
