use chrono::Utc;
use cratestack::{CratestackContext, CratestackError};
use uuid::Uuid;

use crate::cratestack_schema::inputs::{CreateAppItemInput, UpdateAppItemInput};
use crate::cratestack_schema::procedures as p;
use crate::cratestack_schema::{AppItem, Cratestack, DeleteItemResult, app_item};
use crate::idempotency::execute_idempotent;

#[derive(Clone, Default)]
pub struct AppProcedures;

impl p::ProcedureRegistry for AppProcedures {
    async fn list_items(
        &self,
        db: &Cratestack,
        ctx: &CratestackContext,
        args: p::list_items::Args,
        _authorized: p::list_items::Authorized,
    ) -> Result<Vec<AppItem>, CratestackError> {
        let subject = ctx
            .subject()
            .ok_or_else(|| CratestackError::Forbidden("authenticated subject required".to_owned()))?
            .into_owned();

        let items = db
            .app_item()
            .find_many()
            .where_(app_item::ownerSub().eq(subject))
            .run(ctx)
            .await?;

        Ok(match args.args.status {
            Some(status) => items.into_iter().filter(|i| i.status == status).collect(),
            None => items,
        })
    }

    async fn create_item(
        &self,
        db: &Cratestack,
        ctx: &CratestackContext,
        args: p::create_item::Args,
        _authorized: p::create_item::Authorized,
    ) -> Result<AppItem, CratestackError> {
        let input = args.args;
        let idempotency_args = input.clone();
        execute_idempotent(
            db.pool(),
            ctx,
            "createItem",
            &idempotency_args,
            || async move {
                let title = input.title.trim().to_owned();
                if title.is_empty() {
                    return Err(CratestackError::Validation(
                        "title must not be empty".to_owned(),
                    ));
                }
                let subject = ctx
                    .subject()
                    .ok_or_else(|| {
                        CratestackError::Forbidden("authenticated subject required".to_owned())
                    })?
                    .into_owned();

                db.app_item()
                    .create(CreateAppItemInput {
                        id: Uuid::now_v7(),
                        ownerSub: subject,
                        title,
                        notes: input.notes,
                    })
                    .run(ctx)
                    .await
            },
        )
        .await
    }

    async fn update_item(
        &self,
        db: &Cratestack,
        ctx: &CratestackContext,
        args: p::update_item::Args,
        _authorized: p::update_item::Authorized,
    ) -> Result<AppItem, CratestackError> {
        let input = args.args;
        let idempotency_args = input.clone();
        execute_idempotent(
            db.pool(),
            ctx,
            "updateItem",
            &idempotency_args,
            || async move {
                let existing = db
                    .app_item()
                    .find_unique(input.id)
                    .run(ctx)
                    .await?
                    .ok_or_else(|| {
                        CratestackError::NotFound(format!("item {} not found", input.id))
                    })?;

                let subject = ctx.subject().ok_or_else(|| {
                    CratestackError::Forbidden("authenticated subject required".to_owned())
                })?;
                if existing.ownerSub != subject.as_ref() {
                    return Err(CratestackError::Forbidden(
                        "cannot update item owned by another principal".to_owned(),
                    ));
                }

                let title = match input.title {
                    Some(raw) => {
                        let trimmed = raw.trim().to_owned();
                        if trimmed.is_empty() {
                            return Err(CratestackError::Validation(
                                "title must not be empty".to_owned(),
                            ));
                        }
                        Some(trimmed)
                    }
                    None => None,
                };

                db.app_item()
                    .update(input.id)
                    .set(UpdateAppItemInput {
                        ownerSub: None,
                        title,
                        notes: input.notes.map(Some),
                        status: input.status,
                        createdAt: None,
                        updatedAt: Some(Utc::now()),
                    })
                    .run(ctx)
                    .await
            },
        )
        .await
    }

    async fn delete_item(
        &self,
        db: &Cratestack,
        ctx: &CratestackContext,
        args: p::delete_item::Args,
        _authorized: p::delete_item::Authorized,
    ) -> Result<DeleteItemResult, CratestackError> {
        let input = args.args;
        let idempotency_args = input.clone();
        execute_idempotent(
            db.pool(),
            ctx,
            "deleteItem",
            &idempotency_args,
            || async move {
                let existing = db
                    .app_item()
                    .find_unique(input.id)
                    .run(ctx)
                    .await?
                    .ok_or_else(|| {
                        CratestackError::NotFound(format!("item {} not found", input.id))
                    })?;

                let subject = ctx.subject().ok_or_else(|| {
                    CratestackError::Forbidden("authenticated subject required".to_owned())
                })?;
                if existing.ownerSub != subject.as_ref() {
                    return Err(CratestackError::Forbidden(
                        "cannot delete item owned by another principal".to_owned(),
                    ));
                }

                db.app_item().delete(input.id).run(ctx).await?;
                Ok(DeleteItemResult {
                    deleted: true,
                    id: input.id,
                })
            },
        )
        .await
    }
}
