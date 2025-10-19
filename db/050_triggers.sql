-- Additional triggers/functions

-- Ensure order totals are non-negative and consistent
CREATE OR REPLACE FUNCTION calculate_order_totals(p_order_id UUID)
RETURNS VOID AS $$
DECLARE
  v_subtotal INTEGER := 0;
BEGIN
  SELECT COALESCE(SUM(total_price_cents),0)
    INTO v_subtotal
    FROM order_items
    WHERE order_id = p_order_id;

  UPDATE orders
    SET subtotal_cents = v_subtotal,
        total_cents = GREATEST(0, v_subtotal + shipping_cents + tax_cents - discount_cents),
        updated_at = NOW()
    WHERE id = p_order_id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION order_items_after_change()
RETURNS TRIGGER AS $$
BEGIN
  PERFORM calculate_order_totals(NEW.order_id);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS order_items_after_ins ON order_items;
DROP TRIGGER IF EXISTS order_items_after_upd ON order_items;
DROP TRIGGER IF EXISTS order_items_after_del ON order_items;

CREATE TRIGGER order_items_after_ins AFTER INSERT ON order_items
FOR EACH ROW EXECUTE FUNCTION order_items_after_change();

CREATE TRIGGER order_items_after_upd AFTER UPDATE ON order_items
FOR EACH ROW EXECUTE FUNCTION order_items_after_change();

-- For delete, NEW is not available
CREATE OR REPLACE FUNCTION order_items_after_delete()
RETURNS TRIGGER AS $$
BEGIN
  PERFORM calculate_order_totals(OLD.order_id);
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER order_items_after_del AFTER DELETE ON order_items
FOR EACH ROW EXECUTE FUNCTION order_items_after_delete();
