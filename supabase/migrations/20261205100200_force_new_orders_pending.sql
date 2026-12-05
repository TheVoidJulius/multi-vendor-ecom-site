-- The "Users can create orders" policy only checks user_id, so a customer could
-- insert an order that is already 'confirmed'/'delivered' (or with a forged
-- status) and skip payment verification. Force non-admin inserts to 'pending'.
CREATE OR REPLACE FUNCTION public.force_new_order_pending()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND NOT public.has_role(auth.uid(), 'admin') THEN
    NEW.status := 'pending';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER force_new_order_pending
BEFORE INSERT ON public.orders
FOR EACH ROW EXECUTE FUNCTION public.force_new_order_pending();
