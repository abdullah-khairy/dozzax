ALTER TABLE public.amo_products
ADD COLUMN IF NOT EXISTS display_order INTEGER NOT NULL DEFAULT 0;

CREATE INDEX IF NOT EXISTS amo_products_display_order_idx
ON public.amo_products (display_order, id);
