/* OPContextCreateWithCairo() draws with a cairo_t that a backend gives,
   from its matrix and clip. */
#include "Testing.h"

#include <CoreGraphics/CGContext.h>
#include <CoreGraphics/CGAffineTransform.h>
#include <cairo.h>
#include <math.h>

static BOOL eqf(CGFloat a, CGFloat b)
{
  return fabs(a - b) < 1e-4;
}

static uint32_t pixel(cairo_surface_t *surface, int x, int y)
{
  unsigned char *data;

  cairo_surface_flush(surface);
  data = cairo_image_surface_get_data(surface);
  return *(uint32_t *)(data + y * cairo_image_surface_get_stride(surface) + x * 4);
}

int main(void)
{
  START_SET("OPContextCreateWithCairo")

  cairo_surface_t *surface = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, 20, 20);
  cairo_t *cr = cairo_create(surface);
  CGContextRef ctx;
  CGAffineTransform ctm;

  /* A backend's base flip, a user CTM of translation (5, 0), and a clip
     of the left half of the surface. */
  cairo_scale(cr, 1, -1);
  cairo_translate(cr, 0, -20);
  cairo_rectangle(cr, 0, 0, 10, 20);
  cairo_clip(cr);
  cairo_translate(cr, 5, 0);

  ctx = OPContextCreateWithCairo(cr, CGSizeMake(20, 20));
  PASS(ctx != NULL, "OPContextCreateWithCairo() gives a context");
  ctm = CGContextGetCTM(ctx);
  PASS(eqf(ctm.a, 1) && eqf(ctm.d, 1) && eqf(ctm.tx, 5) && eqf(ctm.ty, 0),
    "Its CTM is the cairo matrix without the device flip");

  CGContextSetRGBFillColor(ctx, 1, 0, 0, 1);
  CGContextFillRect(ctx, CGRectMake(0, 0, 10, 5));
  PASS(pixel(surface, 7, 17) == 0xffff0000,
    "It draws in the cairo_t's user space, with y up");
  PASS(pixel(surface, 12, 17) == 0,
    "inside the cairo_t's clip");
  PASS(pixel(surface, 2, 17) == 0, "and not where the CTM moved away from");

  CGContextRelease(ctx);
  PASS(cairo_get_reference_count(cr) == 1,
    "The context releases the cairo_t it retained");
  cairo_destroy(cr);
  cairo_surface_destroy(surface);

  END_SET("OPContextCreateWithCairo")
  return 0;
}
