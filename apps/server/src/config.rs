use std::net::SocketAddr;

#[derive(Debug, Clone)]
pub struct AppConfig {
    pub listen_addr: SocketAddr,
    pub database_url: String,
    pub oidc_issuer: Option<String>,
    pub oidc_jwks_url: Option<String>,
    pub oidc_client_id: Option<String>,
    pub oidc_audiences: Vec<String>,
    pub oidc_require_kid: bool,
}

impl AppConfig {
    pub fn from_env() -> Result<Self, String> {
        Self::from_lookup(|key| std::env::var(key).ok())
    }

    pub fn from_lookup<F>(lookup: F) -> Result<Self, String>
    where
        F: Fn(&str) -> Option<String>,
    {
        let listen_addr = match lookup("LISTEN_ADDR") {
            Some(raw) if !raw.trim().is_empty() => raw
                .parse::<SocketAddr>()
                .map_err(|e| format!("invalid LISTEN_ADDR '{raw}': {e}"))?,
            _ => {
                let port = lookup("PORT")
                    .filter(|s| !s.trim().is_empty())
                    .unwrap_or_else(|| "8080".to_owned());
                format!("0.0.0.0:{port}")
                    .parse::<SocketAddr>()
                    .map_err(|e| format!("invalid PORT '{port}': {e}"))?
            }
        };

        let database_url =
            lookup("DATABASE_URL").ok_or_else(|| "DATABASE_URL must be set".to_owned())?;
        if database_url.trim().is_empty() {
            return Err("DATABASE_URL must not be empty".to_owned());
        }

        let oidc_issuer = lookup("OIDC_ISSUER")
            .or_else(|| lookup("OIDC_ISSUER_URL"))
            .map(|s| s.trim().to_owned())
            .filter(|s| !s.is_empty());

        let oidc_jwks_url = lookup("OIDC_JWKS_URL")
            .map(|s| s.trim().to_owned())
            .filter(|s| !s.is_empty());

        let oidc_client_id = lookup("OIDC_CLIENT_ID")
            .map(|s| s.trim().to_owned())
            .filter(|s| !s.is_empty());

        let oidc_audiences = lookup("OIDC_AUDIENCE")
            .or_else(|| lookup("JWT_AUDIENCE"))
            .map(|raw| {
                raw.split(',')
                    .map(str::trim)
                    .filter(|s| !s.is_empty())
                    .map(ToOwned::to_owned)
                    .collect()
            })
            .unwrap_or_default();

        let oidc_require_kid = lookup("OIDC_REQUIRE_KID")
            .map(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "1" | "true" | "yes"))
            .unwrap_or(true);

        Ok(Self {
            listen_addr,
            database_url,
            oidc_issuer,
            oidc_jwks_url,
            oidc_client_id,
            oidc_audiences,
            oidc_require_kid,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::HashMap;

    #[test]
    fn config_parses_defaults_and_audiences() {
        let env = HashMap::from([
            ("DATABASE_URL", "postgres://app:secret@127.0.0.1:5432/app"),
            ("OIDC_ISSUER_URL", "https://auth.example.test"),
            ("JWT_AUDIENCE", "blueprint-app, mobile-app"),
            ("OIDC_REQUIRE_KID", "false"),
        ]);
        let cfg = AppConfig::from_lookup(|k| env.get(k).map(|v| (*v).to_owned())).unwrap();
        assert_eq!(
            cfg.listen_addr,
            "0.0.0.0:8080".parse::<SocketAddr>().unwrap()
        );
        assert_eq!(
            cfg.oidc_issuer.as_deref(),
            Some("https://auth.example.test")
        );
        assert_eq!(cfg.oidc_client_id, None);
        assert_eq!(cfg.oidc_audiences, vec!["blueprint-app", "mobile-app"]);
        assert!(!cfg.oidc_require_kid);

        let env_with_client = HashMap::from([
            ("DATABASE_URL", "postgres://app:secret@127.0.0.1:5432/app"),
            ("OIDC_CLIENT_ID", "blueprint-app"),
        ]);
        let cfg_with_client =
            AppConfig::from_lookup(|k| env_with_client.get(k).map(|v| (*v).to_owned())).unwrap();
        assert_eq!(
            cfg_with_client.oidc_client_id.as_deref(),
            Some("blueprint-app")
        );
    }

    #[test]
    fn config_rejects_missing_database_url() {
        let env: HashMap<&str, &str> = HashMap::new();
        let err = AppConfig::from_lookup(|k| env.get(k).map(|v| (*v).to_owned())).unwrap_err();
        assert!(err.contains("DATABASE_URL"));
    }
}
