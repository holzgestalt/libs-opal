/** <title>OPSwift</title>

   <abstract>What Swift needs to show CoreGraphics as Apple's does</abstract>

   Apple's Swift overlay adds methods to CGContext whose arguments come in
   another order than the C functions', or as points instead of coordinates.
   These inline functions give them, with Apple's Swift names; the others
   get theirs from CoreGraphics.apinotes.  Only Swift sees this header.

   This library is free software; you can redistribute it and/or
   modify it under the terms of the GNU Lesser General Public
   License as published by the Free Software Foundation; either
   version 2.1 of the License, or (at your option) any later version.

   This library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Lesser General Public License for more details.

   You should have received a copy of the GNU Lesser General Public
   License along with this library; if not, write to the Free Software
   Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110 USA.
   */

#ifndef OPAL_OPSwift_h
#define OPAL_OPSwift_h

#include <CoreGraphics/CGContext.h>

#define OP_SWIFT_NAME(name) __attribute__((swift_name(#name)))

CF_IMPLICIT_BRIDGING_ENABLED

static inline void __OPContextMoveTo(CGContextRef c, CGPoint point)
  OP_SWIFT_NAME(CGContext.move(self:to:))
{
  CGContextMoveToPoint(c, point.x, point.y);
}

static inline void __OPContextAddLineTo(CGContextRef c, CGPoint point)
  OP_SWIFT_NAME(CGContext.addLine(self:to:))
{
  CGContextAddLineToPoint(c, point.x, point.y);
}

static inline void __OPContextAddCurve(CGContextRef c, CGPoint end,
  CGPoint control1, CGPoint control2)
  OP_SWIFT_NAME(CGContext.addCurve(self:to:control1:control2:))
{
  CGContextAddCurveToPoint(c, control1.x, control1.y, control2.x, control2.y,
    end.x, end.y);
}

static inline void __OPContextAddQuadCurve(CGContextRef c, CGPoint end,
  CGPoint control)
  OP_SWIFT_NAME(CGContext.addQuadCurve(self:to:control:))
{
  CGContextAddQuadCurveToPoint(c, control.x, control.y, end.x, end.y);
}

static inline void __OPContextAddArc(CGContextRef c, CGPoint center,
  CGFloat radius, CGFloat startAngle, CGFloat endAngle, bool clockwise)
  OP_SWIFT_NAME(CGContext.addArc(self:center:radius:startAngle:endAngle:clockwise:))
{
  CGContextAddArc(c, center.x, center.y, radius, startAngle, endAngle,
    clockwise ? 1 : 0);
}

static inline void __OPContextAddArcToPoint(CGContextRef c,
  CGPoint tangent1End, CGPoint tangent2End, CGFloat radius)
  OP_SWIFT_NAME(CGContext.addArc(self:tangent1End:tangent2End:radius:))
{
  CGContextAddArcToPoint(c, tangent1End.x, tangent1End.y,
    tangent2End.x, tangent2End.y, radius);
}

static inline void __OPContextDrawImage(CGContextRef c, CGImageRef image,
  CGRect rect)
  OP_SWIFT_NAME(CGContext.draw(self:_:in:))
{
  CGContextDrawImage(c, rect, image);
}

static inline void __OPContextDrawImageTiled(CGContextRef c, CGImageRef image,
  CGRect rect, bool byTiling)
  OP_SWIFT_NAME(CGContext.draw(self:_:in:byTiling:))
{
  if (byTiling)
    {
      CGContextDrawTiledImage(c, rect, image);
    }
  else
    {
      CGContextDrawImage(c, rect, image);
    }
}

static inline void __OPContextSetTextPosition(CGContextRef c, CGPoint point)
  OP_SWIFT_NAME(setter:CGContext.textPosition(self:_:))
{
  CGContextSetTextPosition(c, point.x, point.y);
}

CF_IMPLICIT_BRIDGING_DISABLED

#undef OP_SWIFT_NAME

#endif /* OPAL_OPSwift_h */
