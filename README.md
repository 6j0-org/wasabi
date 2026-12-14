# wasabi

OpenTofu configuration for 6j0.org's Wasabi buckets, IAM users, policies, and
access keys. State is stored in the `wasabi-tfstate` bucket.

## CI

[`.woodpecker/opentofu.yaml`](.woodpecker/opentofu.yaml) runs on
<https://woodpecker.6j0.org>. On a pull request to `main`, it runs `tofu plan`.
Review the plan in the `plan` step's logs, linked from the pull request's
pipeline status. On a push to `main`, it runs `tofu apply`.

### Woodpecker secrets

Add this in the repo's **Settings -> Secrets** in Woodpecker:

| Name | Value | Events |
|---|---|---|
| `wasabi_secret_access_key` | The secret for the `tofu` user's access key. The key ID is set in the pipeline. | `push`, `pull_request` |
