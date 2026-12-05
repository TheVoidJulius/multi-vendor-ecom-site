-- Reviews can be inserted/updated by their author via RLS, which let anyone
-- publish a review immediately (is_approved = true) or flag it as a verified
-- purchase. Restrict those moderation columns to admins / service role.
CREATE OR REPLACE FUNCTION public.protect_review_moderation_columns()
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
    NEW.is_approved := false;
    NEW.is_verified_purchase := false;
  ELSE
    NEW.is_approved := OLD.is_approved;
    NEW.is_verified_purchase := OLD.is_verified_purchase;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER protect_review_moderation_columns
BEFORE INSERT OR UPDATE ON public.reviews
FOR EACH ROW EXECUTE FUNCTION public.protect_review_moderation_columns();
