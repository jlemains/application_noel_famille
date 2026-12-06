-- À lancer une fois dans Supabase (SQL Editor).
-- 1) Suppression "douce" : un cadeau déjà réservé reste en base (masqué) jusqu'à ce que
--    la personne qui l'avait pris ait vu l'alerte et cliqué "OK, j'ai vu".
alter table public.wishlist add column if not exists deleted_at timestamptz;

-- 2) Commentaires sur les cadeaux
--    kind = 'note'     : note entre lutins, cachée au destinataire (visible des parents pour un enfant)
--    kind = 'question' : question au destinataire, visible par tous ; il répond dans "answer"
create table if not exists public.gift_comments (
    id uuid primary key default gen_random_uuid(),
    item_id uuid not null references public.wishlist(id) on delete cascade,
    author_id uuid not null references public.users(id) on delete cascade,
    kind text not null check (kind in ('note', 'question')),
    body text not null,
    answer text,
    answered_by uuid references public.users(id) on delete set null,
    answered_at timestamptz,
    answer_seen boolean not null default false, -- l'auteur de la question a vu la réponse
    created_at timestamptz not null default now()
);

create index if not exists gift_comments_item_id_idx on public.gift_comments(item_id);

-- Même modèle d'accès que le reste de l'app (pas de comptes, clé publishable)
alter table public.gift_comments enable row level security;
drop policy if exists "gift_comments ouverts" on public.gift_comments;
create policy "gift_comments ouverts" on public.gift_comments
    for all to anon, authenticated using (true) with check (true);
