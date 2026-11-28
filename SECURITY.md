# Security

To report a security vulnerability, email [nh.local11@gmail.com](mailto:nh.local11@gmail.com) with a concise description and reproduction steps. Avoid posting exploit details, private data, database backups, or logs in a public issue. Ordinary bugs and feature requests can be filed in [GitHub Issues](https://github.com/NHLOCAL/KolHaShiurim/issues).

The current application is local Windows software. It no longer requires activation, a license file, or a computer hardware fingerprint. Access to transfer destinations is still controlled by the configured user, device, and rabbi permissions. The Windows account running the application also needs appropriate file system permissions.

## Kiosk authentication and file operations

The kiosk fork requires an administrator password. First setup is available only through the administration entry point; no password is preconfigured. User, administrator and moderator password records use independently random 16-byte salts and PBKDF2-HMAC-SHA256 (600,000 iterations), calculated outside the UI isolate. An in-process failed-login throttle limits repeated attempts. Protect the database and backups with Windows permissions: they contain password hashes and authorization records, and access by another process under the same Windows user is outside the application authentication boundary.

USB registration identifies the volume serial number, not a cryptographic hardware token. The combined login policy requires both a password and the registered volume, but the volume identifier can be cloned by someone with suitable OS access. Use KioskLock/Windows restrictions for the workstation boundary. The two entry points share the same user's local database, with cross-process change detection and a SQLite busy timeout.

Source and destination paths are checked lexically and against the filesystem. Traversal, links/junctions, alternate data streams and executable file types are rejected by the user file picker. Mutations recheck authorization. Copies use private staging, content hashes and atomic publication without replacing an existing file. Source deletion requires explicit selection, waits for the correction window to close, and checks that source and destination still match the successful transfer. These checks protect against accidental changes; a hostile process with full access to the same filesystem can still race local operations.

Pending moderation files are stored outside the configured public destination trees. Only authenticated administrators or moderators may preview/approve/reject them. They are not encrypted at rest: do not expose the application's support directory through another program's library or file shares. Setting backups include user and moderator password hashes; administrator credentials are preserved from the current installation when importing settings.

## Repository history and local data

An earlier revision committed a private signing key, `private.pem`, associated with the former public license verifier. Both the activation mechanism and the key files have been removed from the current source. Git history can still contain those files. Treat that signing key as retired: never use it to sign or verify a new license or for any other purpose. Deleting files from the current tree does not erase historical commits.

The repository has received a focused check for known key material, logs, obsolete sales and activation documents, and generated files. This is not a guarantee that every historical commit or local installation is free of identifying information. Before sharing a clone or logs, inspect its full history and local files for information specific to your environment. No Git history rewrite is part of this transition.

The application stores its SQLite database in the user's Documents directory as `kol_hashiurim.sqlite`. Upgrades use an existing `torah_shiurim.sqlite` in place when the current filename does not exist, preserving its data and WAL sidecars. If both files exist, `kol_hashiurim.sqlite` takes precedence; they are not merged automatically. Settings can be exported to JSON from the Settings tab. Runtime logs are stored in the application's support directory under `logs/app_log.txt`. These files can contain names, device identifiers, file paths, and activity records. Keep them private, and redact relevant details before attaching them to a report.

See [LICENSE](LICENSE) for the project license and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for dependency and optional tool terms.
