begin;
alter table public.mangas rename constraint mangas_di_rotaerc_fkey to mangas_creador_id_fkey;
alter table public.perfiles rename constraint perfiles_diid_fkey to perfiles_id_fkey;
alter table public.solicitudes_creador rename constraint "solicitudes_creador_di_oirausuario usne_idaercru_fkey" to solicitudes_creador_usuario_id_fkey;
alter index if exists public.mangas_owner_idx rename to mangas_creador_id_idx;
alter index if exists public.solicitudes_user_idx rename to solicitudes_creador_usuario_id_idx;
commit;