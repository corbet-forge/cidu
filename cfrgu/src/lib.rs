//! cfrgu: access mirroring of cfrg: the role map and grants, the identity map, the paced apply executor
//! and the membership of copies.
//!
//! The semantics contract for this crate is `docs/access-sync.md` in
//! `corbet-forge/cfrg` (<https://git.corbet.ch/corbet-forge/cfrg.git>).

#![forbid(unsafe_code)]

pub(crate) use cfrgl::{failure, Result};

pub mod access;
pub mod copy_access;
