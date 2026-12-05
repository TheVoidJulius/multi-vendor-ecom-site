-- Vendors can insert/update their own row via RLS, which let them set
-- status = 'approved', commission_rate and payout totals themselves.
-- Only admins (or the service role, where auth.uid() is null) may touch these.
CREATE OR REPLACE FUNCTION public.protect_vendor_privileged_columns()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
BEGIN
  IF auth.uid() IS NULL OR public.has_role(auth.uid(), 'admin') THEN
    RETURN NEW;
  END IF;

  IF TG_OP = 'INSERT' THEN
    IF NEW.status <> 'pending'
       OR NEW.commission_rate <> 10
       OR NEW.total_earnings <> 0
       OR NEW.total_paid <> 0 THEN
      RAISE EXCEPTION 'Only admins can set vendor status, commission or payout totals';
    END IF;
  ELSIF NEW.status IS DISTINCT FROM OLD.status
     OR NEW.commission_rate IS DISTINCT FROM OLD.commission_rate
     OR NEW.total_earnings IS DISTINCT FROM OLD.total_earnings
     OR NEW.total_paid IS DISTINCT FROM OLD.total_paid
     OR NEW.user_id IS DISTINCT FROM OLD.user_id THEN
    RAISE EXCEPTION 'Only admins can change vendor status, commission or payout totals';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER protect_vendor_privileged_columns
BEFORE INSERT OR UPDATE ON public.vendors
FOR EACH ROW EXECUTE FUNCTION public.protect_vendor_privileged_columns();
